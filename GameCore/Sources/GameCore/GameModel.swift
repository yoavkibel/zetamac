import Foundation
import Observation

/// The state that views bind to. Platform independent.
@MainActor
@Observable
public final class GameModel {
    /// The sidebar destinations.
    public enum Page: CaseIterable, Sendable {
        case home, training
    }

    /// Where the current page is in a round. Levels are played on Home, drills on Training.
    public enum Screen: Sendable {
        case ready, playing, results
    }

    public enum Sheet: String, Identifiable, Sendable {
        case customDrill, history
        public var id: String { rawValue }
    }

    public struct Summary: Equatable, Sendable {
        public let result: RoundResult
        /// Best score under the same rules before this round.
        public let previousBest: Int?
        /// `nil` for training.
        public let level: Level?
        /// True when this round cleared a level for the first time.
        public let completedNewLevel: Bool

        public var stars: Int { level?.stars(for: result) ?? 0 }
        public var personalBest: Int { max(result.score, previousBest ?? 0) }
        public var isNewBest: Bool { result.score > (previousBest ?? 0) }
    }

    public private(set) var page: Page = .home
    public private(set) var screen: Screen = .ready
    public var sheet: Sheet?
    /// The custom drill, and in `duration` the chosen training length.
    /// Level rounds always use `GameSettings.standard`.
    public private(set) var settings: GameSettings
    public private(set) var history: [RoundResult]
    public private(set) var progress: LevelProgress
    /// The training report card, computed again after each round.
    public private(set) var transcript: Transcript
    public private(set) var dailyStreak = 0
    public private(set) var playedToday = false
    public private(set) var round: RoundEngine?
    /// The level being played. `nil` for training or when no round is running.
    public private(set) var roundLevel: Level?
    public private(set) var secondsLeft = 0
    public private(set) var summary: Summary?
    /// The rank whose promotion is on screen, or about to be.
    public private(set) var promotion: Rank?
    /// True when the player asked to see it again, so it can start at once.
    public private(set) var isPromotionReplay = false
    /// Set when loading or saving failed.
    public private(set) var storageError: String?

    private let store: any GameStore
    private let now: () -> Duration
    private let date: () -> Date
    private let calendar: Calendar
    private let makeSeed: () -> UInt64
    /// Why nothing can be saved this launch. It stays on screen.
    private let permanentError: String?

    public init(
        store: any GameStore,
        table: LevelTable = .standard,
        now: (() -> Duration)? = nil,
        date: @escaping () -> Date = { Date() },
        calendar: Calendar = .current,
        makeSeed: @escaping () -> UInt64 = { .random(in: .min ... .max) },
        permanentError: String? = nil
    ) {
        self.store = store
        self.permanentError = permanentError
        self.date = date
        self.calendar = calendar
        self.makeSeed = makeSeed
        if let now {
            self.now = now
        } else {
            let origin = ContinuousClock.now
            self.now = { origin.duration(to: .now) }
        }
        var data = SaveData()
        var error = permanentError
        do {
            data = try store.load()
        } catch let failure {
            error = "Could not read saved data: \(failure.localizedDescription)"
        }
        self.storageError = error
        settings = data.settings.isValid ? data.settings : .standard
        history = data.history
        progress = LevelProgress(history: data.history, table: table)
        transcript = Transcript(history: data.history, now: date(), calendar: calendar)
        refreshStreak()
    }

    public var advice: MentorAdvice {
        MentorAdvice.make(progress: progress, summary: summary)
    }

    /// The rank to show on the character. It stays the old one until a promotion has been seen.
    public var shownRank: Rank {
        promotion?.previous ?? progress.rank
    }

    /// Plays the promotion into `rank`. Does nothing during a round or for the starting rank.
    public func showPromotion(_ rank: Rank) {
        guard round == nil, rank.previous != nil else { return }
        isPromotionReplay = true
        promotion = rank
    }

    public func dismissPromotion() {
        promotion = nil
    }

    /// Starts the first level not yet completed.
    public func playCurrentLevel() {
        start(level: progress.currentLevel)
    }

    /// Does nothing for a locked level or while a round is running.
    public func play(level number: Int) {
        guard let level = progress.table.level(number), progress.isUnlocked(level) else { return }
        start(level: level)
    }

    /// Does nothing for invalid rules or while a round is running.
    public func startTraining(_ rules: GameSettings) {
        guard rules.isValid else { return }
        start(level: nil, rules: rules)
    }

    public func start(_ drill: Drill) {
        startTraining(drill.settings(duration: settings.duration))
    }

    public func setTrainingDuration(_ seconds: Int) {
        var changed = settings
        changed.duration = seconds
        update(settings: changed)
    }

    /// Switches page. A round in progress has to finish or be quit first.
    public func show(_ page: Page) {
        guard round == nil else { return }
        self.page = page
        summary = nil
        promotion = nil
        screen = .ready
    }

    /// Another round of the same kind. After a first clear it moves on to the next level.
    public func playAgain() {
        guard let summary else { return playCurrentLevel() }
        if summary.level == nil {
            startTraining(summary.result.settings)
        } else if summary.completedNewLevel {
            playCurrentLevel()
        } else if let level = summary.level {
            start(level: level)
        }
    }

    private func start(level: Level?, rules: GameSettings = .standard) {
        guard round == nil else { return }
        page = level == nil ? .training : .home
        let time = now()
        round = RoundEngine(settings: rules, seed: makeSeed(), startTime: time, target: level?.target)
        roundLevel = level
        secondsLeft = rules.duration
        summary = nil
        promotion = nil
        sheet = nil
        screen = .playing
    }

    /// Call on every change of the answer field. Returns `true` when the field should be cleared.
    public func submit(_ input: String) -> Bool {
        let time = now()
        let solved = round?.submit(input, at: time) ?? false
        tick()
        return solved
    }

    /// Updates the countdown and ends the round when time is up or the level target is reached.
    public func tick() {
        guard let round else { return }
        let time = now()
        if round.isFinished(at: time) {
            finish(round)
        } else {
            let left = Int((round.remaining(at: time) / .seconds(1)).rounded(.up))
            if left != secondsLeft { secondsLeft = left }
        }
    }

    /// Leaves the round without recording it.
    public func quit() {
        round = nil
        roundLevel = nil
        screen = .ready
    }

    /// Leaves the results of the last round. `summary` stays until the page changes or a new
    /// round starts, so the map can still celebrate it.
    public func showReady() {
        guard round == nil else { return }
        screen = .ready
    }

    /// Saves the custom drill. The training-only types are fixed drills, never the custom one.
    public func update(settings newSettings: GameSettings) {
        guard newSettings.isValid, newSettings.special == nil else { return }
        settings = newSettings
        persist { try store.save(newSettings) }
    }

    /// Call when the app becomes active, since the day may have changed.
    public func refreshStreak() {
        let today = date()
        transcript = Transcript(history: history, now: today, calendar: calendar)
        dailyStreak = DailyStreak.length(dates: history.map(\.date), now: today, calendar: calendar)
        playedToday = history.contains { calendar.isDate($0.date, inSameDayAs: today) }
    }

    private func finish(_ engine: RoundEngine) {
        let level = roundLevel
        let result = engine.result(date: date(), level: level?.number)
        let wasCompleted = level.map(progress.isCompleted) ?? true
        let previousBest = Scoring.personalBest(for: result.settings, in: history)
        history.append(result)
        progress = LevelProgress(history: history, table: progress.table)
        summary = Summary(
            result: result,
            previousBest: previousBest,
            level: level,
            completedNewLevel: !wasCompleted && level.map(progress.isCompleted) == true)
        if let level, summary?.completedNewLevel == true, progress.rank != Rank(level: level.number) {
            isPromotionReplay = false
            promotion = progress.rank
        }
        round = nil
        roundLevel = nil
        secondsLeft = 0
        screen = .results
        refreshStreak()
        persist { try store.add(result) }
    }

    private func persist(_ write: () throws -> Void) {
        do {
            try write()
            storageError = permanentError
        } catch {
            storageError = "Could not save: \(error.localizedDescription)"
        }
    }
}

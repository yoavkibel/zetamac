import Foundation
import Observation

/// The state that views bind to. Platform independent.
@MainActor
@Observable
public final class GameModel {
    public enum Screen: Sendable {
        case home, playing, results, settings, history
    }

    public struct Summary: Equatable, Sendable {
        public let result: RoundResult
        /// Best score under the same rules before this round.
        public let previousBest: Int?

        public var personalBest: Int { max(result.score, previousBest ?? 0) }
        public var isNewBest: Bool { result.score > (previousBest ?? 0) }
    }

    public var screen: Screen = .home
    public private(set) var settings: GameSettings
    public private(set) var history: [RoundResult]
    public private(set) var round: RoundEngine?
    public private(set) var secondsLeft = 0
    public private(set) var summary: Summary?
    /// Set when loading or saving failed.
    public private(set) var storageError: String?

    private let store: any GameStore
    private let now: () -> Duration
    private let makeSeed: () -> UInt64

    public init(
        store: any GameStore,
        now: (() -> Duration)? = nil,
        makeSeed: @escaping () -> UInt64 = { .random(in: .min ... .max) }
    ) {
        self.store = store
        self.makeSeed = makeSeed
        if let now {
            self.now = now
        } else {
            let origin = ContinuousClock.now
            self.now = { origin.duration(to: .now) }
        }
        var data = SaveData()
        do {
            data = try store.load()
        } catch {
            storageError = "Could not read saved data: \(error.localizedDescription)"
        }
        settings = data.settings.isValid ? data.settings : .standard
        history = data.history
    }

    public var personalBest: Int? {
        Scoring.personalBest(for: settings, in: history)
    }

    public func start() {
        let time = now()
        round = RoundEngine(settings: settings, seed: makeSeed(), startTime: time)
        secondsLeft = settings.duration
        summary = nil
        screen = .playing
    }

    /// Call on every change of the answer field. Returns `true` when the field should be cleared.
    public func submit(_ input: String) -> Bool {
        let time = now()
        let solved = round?.submit(input, at: time) ?? false
        tick()
        return solved
    }

    /// Updates the countdown and ends the round when time is up.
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
        screen = .home
    }

    public func update(settings newSettings: GameSettings) {
        guard newSettings.isValid else { return }
        settings = newSettings
        persist()
    }

    private func finish(_ engine: RoundEngine) {
        let result = engine.result(date: Date())
        summary = Summary(
            result: result,
            previousBest: Scoring.personalBest(for: result.settings, in: history))
        history.append(result)
        round = nil
        secondsLeft = 0
        screen = .results
        persist()
    }

    private func persist() {
        do {
            try store.save(SaveData(settings: settings, history: history))
            storageError = nil
        } catch {
            storageError = "Could not save: \(error.localizedDescription)"
        }
    }
}

import Foundation
import Testing
@testable import GameCore

@MainActor
@Suite struct GameModelTests {
    final class Clock { var time = Duration.zero }

    private func makeModel(_ store: SwiftDataGameStore, _ clock: Clock) -> GameModel {
        GameModel(store: store, now: { clock.time }, makeSeed: { 7 })
    }

    /// Solves up to `count` problems. A level ends at its target; otherwise the clock runs out.
    private func finishRound(_ model: GameModel, _ clock: Clock, solving count: Int) throws {
        for _ in 0..<count where model.round != nil {
            let answer = try #require(model.round?.problem.answer)
            let solved = model.submit(String(answer))
            #expect(solved)
        }
        clock.time += .seconds(120)
        model.tick()
    }

    @Test func clearingALevelUnlocksTheNextAndIsSaved() throws {
        let store = try SwiftDataGameStore(url: nil)
        let clock = Clock()
        let model = makeModel(store, clock)

        model.play(level: 2)
        #expect(model.round == nil, "level 2 starts locked")

        model.playCurrentLevel()
        try finishRound(model, clock, solving: 15)

        #expect(model.screen == .results)
        #expect(model.summary?.completedNewLevel == true)
        // The fake clock never moved, so this was instant.
        #expect(model.summary?.stars == 3)
        #expect(model.progress.currentLevel.number == 2)
        #expect(model.dailyStreak == 1 && model.playedToday)
        #expect(try store.load().history.map(\.level) == [1])

        model.playAgain()
        #expect(model.roundLevel?.number == 2)
    }

    @Test func missingTheTargetRetriesTheSameLevel() throws {
        let clock = Clock()
        let model = makeModel(try SwiftDataGameStore(url: nil), clock)
        model.playCurrentLevel()
        try finishRound(model, clock, solving: 14)

        #expect(model.summary?.completedNewLevel == false)
        #expect(model.advice.mood == .encouraging)
        model.playAgain()
        #expect(model.roundLevel?.number == 1)
    }

    @Test func levelsIgnoreTrainingSettings() throws {
        let model = makeModel(try SwiftDataGameStore(url: nil), Clock())
        model.update(settings: GameSettings(enabled: [.add], addLeft: IntRange(1, 1)))

        model.playCurrentLevel()
        #expect(model.round?.settings == .standard)
        model.quit()

        model.startTraining(model.settings)
        #expect(model.round?.settings == model.settings)
        #expect(model.roundLevel == nil)
        #expect(model.page == .training)
    }

    @Test func drillsUseTheChosenLengthAndReplayTheSameRules() throws {
        let clock = Clock()
        let model = makeModel(try SwiftDataGameStore(url: nil), clock)
        let tables = try #require(Drill.all.first { $0.title == "Times tables" })
        model.setTrainingDuration(30)
        model.start(tables)
        #expect(model.secondsLeft == 30)
        try finishRound(model, clock, solving: 3)

        #expect(model.progress.xp == 3)
        #expect(model.progress.currentLevel.number == 1)
        model.playAgain()
        #expect(model.round?.settings == tables.settings(duration: 30))
    }

    @Test func pagesCannotChangeDuringARound() throws {
        let model = makeModel(try SwiftDataGameStore(url: nil), Clock())
        #expect(model.page == .home)
        model.playCurrentLevel()
        #expect(model.page == .home)
        model.show(.training)
        #expect(model.page == .home && model.screen == .playing)
        model.quit()
        model.show(.training)
        #expect(model.page == .training && model.screen == .ready)
    }

    @Test func leavingResultsKeepsTheSummaryUntilThePageChanges() throws {
        let clock = Clock()
        let model = makeModel(try SwiftDataGameStore(url: nil), clock)
        model.playCurrentLevel()
        try finishRound(model, clock, solving: 15)

        model.showReady()
        #expect(model.screen == .ready && model.summary?.completedNewLevel == true)
        model.show(.home)
        #expect(model.summary == nil)
    }

    @Test func clearingTheLastLevelOfARankPromotes() throws {
        let clock = Clock()
        let model = makeModel(try SwiftDataGameStore(url: nil), clock)
        for number in 1...5 {
            #expect(model.promotion == nil)
            model.playCurrentLevel()
            try finishRound(model, clock, solving: LevelTable.standard.levels[number - 1].target)
        }
        #expect(model.promotion == .mathClubKid)
        #expect(model.shownRank == .freshman, "no spoilers until it has been seen")

        model.dismissPromotion()
        #expect(model.shownRank == .mathClubKid)

        model.play(level: 5)
        try finishRound(model, clock, solving: LevelTable.standard.levels[4].target)
        #expect(model.promotion == nil, "clearing it again is not a promotion")
    }

    @Test func promotionsReplayOnlyOutsideARoundAndAboveTheFirstRank() throws {
        let model = makeModel(try SwiftDataGameStore(url: nil), Clock())
        model.showPromotion(.freshman)
        #expect(model.promotion == nil)

        model.showPromotion(.analyst)
        #expect(model.promotion == .analyst)
        model.playCurrentLevel()
        #expect(model.promotion == nil)
        model.showPromotion(.analyst)
        #expect(model.promotion == nil)
    }

    @Test func quittingRecordsNothing() throws {
        let model = makeModel(try SwiftDataGameStore(url: nil), Clock())
        model.playCurrentLevel()
        model.quit()
        #expect(model.history.isEmpty && model.screen == .ready)
    }

    @Test func trainingTypesPlayThroughAndNeverBecomeTheCustomDrill() throws {
        let clock = Clock()
        let model = makeModel(try SwiftDataGameStore(url: nil), clock)
        let gauntlet = try #require(Drill.all.first { $0.title == "Gauntlet" })
        model.start(gauntlet)
        try finishRound(model, clock, solving: 3)
        #expect(model.transcript.grade(for: gauntlet) != nil)
        #expect(model.transcript.solvedToday == 3)
        #expect(model.progress.currentLevel.number == 1)

        let before = model.settings
        model.update(settings: gauntlet.settings(duration: 60))
        #expect(model.settings == before)
    }
}

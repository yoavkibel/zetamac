import Foundation
import Testing
@testable import GameCore

@MainActor
@Suite struct GameModelTests {
    final class Clock { var time = Duration.zero }

    private func makeModel(_ store: SwiftDataGameStore, _ clock: Clock) -> GameModel {
        GameModel(store: store, now: { clock.time }, makeSeed: { 7 })
    }

    /// Solves `count` problems and runs out the clock.
    private func finishRound(_ model: GameModel, _ clock: Clock, solving count: Int) throws {
        for _ in 0..<count {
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
        #expect(model.summary?.stars == 1)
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

    @Test func levelsIgnorePracticeSettings() throws {
        let model = makeModel(try SwiftDataGameStore(url: nil), Clock())
        model.update(settings: GameSettings(enabled: [.add], addLeft: IntRange(1, 1)))

        model.playCurrentLevel()
        #expect(model.round?.settings == .standard)
        model.quit()

        model.startPractice()
        #expect(model.round?.settings == model.settings)
        #expect(model.roundLevel == nil)
    }

    @Test func quittingRecordsNothing() throws {
        let model = makeModel(try SwiftDataGameStore(url: nil), Clock())
        model.playCurrentLevel()
        model.quit()
        #expect(model.history.isEmpty && model.screen == .home)
    }
}

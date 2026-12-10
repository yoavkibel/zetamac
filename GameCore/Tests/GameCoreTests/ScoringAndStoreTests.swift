import Foundation
import Testing
@testable import GameCore

private func result(_ score: Int, _ settings: GameSettings = .standard) -> RoundResult {
    RoundResult(date: Date(timeIntervalSince1970: 0), settings: settings, score: score, fastestAnswer: 1)
}

private func temporaryFile() -> URL {
    FileManager.default.temporaryDirectory
        .appending(path: UUID().uuidString)
        .appending(path: "save.json")
}

@Suite struct ScoringTests {
    @Test(arguments: [(0, 1), (29, 1), (30, 2), (49, 2), (50, 3)])
    func stars(score: Int, expected: Int) {
        #expect(Scoring.stars(for: score) == expected)
    }

    @Test func personalBestIsPerRuleSet() {
        let addOnly = GameSettings(enabled: [.add])
        let history = [result(40), result(90, addOnly), result(35)]
        #expect(Scoring.personalBest(for: .standard, in: history) == 40)
        #expect(Scoring.personalBest(for: addOnly, in: history) == 90)
        #expect(Scoring.personalBest(for: GameSettings(enabled: [.divide]), in: history) == nil)
    }

    @Test func unusedRangesDoNotSplitPersonalBest() {
        let a = GameSettings(enabled: [.add])
        let b = GameSettings(enabled: [.add], mulLeft: IntRange(3, 9))
        #expect(a.hasSameRules(as: b))
    }
}

@Suite struct StoreTests {
    @Test func roundTrips() throws {
        let store = JSONGameStore(fileURL: temporaryFile())
        #expect(try store.load() == SaveData())
        let data = SaveData(settings: GameSettings(enabled: [.add]), history: [result(12)])
        try store.save(data)
        #expect(try store.load() == data)
    }

    @Test func damagedFileIsKeptAside() throws {
        let url = temporaryFile()
        let folder = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: url)

        #expect(throws: (any Error).self) { try JSONGameStore(fileURL: url).load() }

        let files = try FileManager.default.contentsOfDirectory(atPath: folder.path)
        #expect(files.count == 1 && files[0].hasPrefix("save.damaged-"))
    }
}

@MainActor
@Suite struct GameModelTests {
    final class Clock { var time = Duration.zero }

    @Test func fullRoundIsRecorded() throws {
        let store = JSONGameStore(fileURL: temporaryFile())
        let clock = Clock()
        let model = GameModel(store: store, now: { clock.time }, makeSeed: { 7 })

        model.start()
        clock.time = .seconds(2)
        let answer = try #require(model.round?.problem.answer)
        let solved = model.submit(String(answer))
        #expect(solved)
        #expect(model.secondsLeft == 118)

        clock.time = .seconds(120)
        model.tick()
        #expect(model.screen == .results)
        #expect(model.summary?.result.score == 1)
        #expect(model.summary?.isNewBest == true)
        #expect(try store.load().history.count == 1)
    }

    @Test func quittingRecordsNothing() {
        let model = GameModel(store: JSONGameStore(fileURL: temporaryFile()))
        model.start()
        model.quit()
        #expect(model.history.isEmpty && model.screen == .home)
    }
}

import Foundation
import Testing
@testable import GameCore

private func temporaryFolder() throws -> URL {
    let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    return folder
}

private func result(_ score: Int, at seconds: TimeInterval, level: Int? = nil) -> RoundResult {
    RoundResult(
        date: Date(timeIntervalSince1970: seconds), settings: .standard,
        score: score, fastestAnswer: 1.5, level: level)
}

@MainActor
@Suite struct StoreTests {
    @Test func roundsAndSettingsSurviveReopening() throws {
        let url = try temporaryFolder().appending(path: "test.store")
        let older = RoundResult(
            date: Date(timeIntervalSince1970: 100), settings: .standard,
            score: 15, fastestAnswer: 1.5, level: 1, finishTime: 64.5)
        let newer = result(20, at: 200)
        do {
            let store = try SwiftDataGameStore(url: url)
            #expect(try store.load() == SaveData())
            try store.add(newer)
            try store.add(older)
            try store.save(GameSettings(enabled: [.add]))
        }
        let data = try SwiftDataGameStore(url: url).load()
        #expect(data.history == [older, newer])
        #expect(data.settings == GameSettings(enabled: [.add]))
    }

    @Test func importsTheOldJSONSaveOnce() throws {
        let folder = try temporaryFolder()
        let legacy = folder.appending(path: "save.json")
        // Exactly what version 0.1 wrote: no `level` key.
        let old = SaveData(settings: GameSettings(enabled: [.divide]), history: [result(33, at: 50)])
        try JSONEncoder().encode(old).write(to: legacy)
        let url = folder.appending(path: "test.store")

        #expect(try SwiftDataGameStore(url: url, legacyFile: legacy).load() == old)
        let again = try SwiftDataGameStore(url: url, legacyFile: legacy).load()
        #expect(again == old)
        #expect(FileManager.default.fileExists(atPath: legacy.path))
    }

    @Test func damagedOldSaveIsKeptAside() throws {
        let folder = try temporaryFolder()
        let legacy = folder.appending(path: "save.json")
        try Data("not json".utf8).write(to: legacy)
        let store = try SwiftDataGameStore(url: nil, legacyFile: legacy)

        #expect(throws: (any Error).self) { try store.load() }

        let files = try FileManager.default.contentsOfDirectory(atPath: folder.path)
        #expect(files.count == 1 && files[0].hasPrefix("save.damaged-"))
    }
}

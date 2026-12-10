import Foundation
import SwiftData

public struct SwiftDataGameStore: GameStore {
    private let context: ModelContext
    private let legacyFile: URL?

    /// Pass `url: nil` to keep everything in memory.
    /// `legacyFile` is the JSON save of version 0.1, imported once and left in place.
    public init(url: URL?, legacyFile: URL? = nil) throws {
        let configuration: ModelConfiguration
        if let url {
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            configuration = ModelConfiguration(url: url, cloudKitDatabase: .none)
        } else {
            configuration = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        }
        let container = try ModelContainer(
            for: RoundRecord.self, SettingsRecord.self, configurations: configuration)
        context = ModelContext(container)
        context.autosaveEnabled = false
        self.legacyFile = legacyFile
    }

    private static var folder: URL {
        URL.applicationSupportDirectory.appending(path: "MathRush", directoryHint: .isDirectory)
    }
    public static var defaultURL: URL { folder.appending(path: "MathRush.store") }
    public static var defaultLegacyFile: URL { folder.appending(path: "save.json") }

    public func load() throws -> SaveData {
        try importLegacySaveIfNeeded()
        let rounds = try context.fetch(
            FetchDescriptor<RoundRecord>(sortBy: [SortDescriptor(\.date)]))
        var data = SaveData(history: try rounds.map { try $0.result() })
        if let record = try settingsRecord() {
            data.settings = try JSONDecoder().decode(GameSettings.self, from: record.settings)
        }
        return data
    }

    public func add(_ result: RoundResult) throws {
        context.insert(try RoundRecord(result))
        try context.save()
    }

    public func save(_ settings: GameSettings) throws {
        try put(settings)
        try context.save()
    }

    private func settingsRecord() throws -> SettingsRecord? {
        try context.fetch(FetchDescriptor<SettingsRecord>()).first
    }

    private func put(_ settings: GameSettings) throws {
        let data = try JSONEncoder().encode(settings)
        if let record = try settingsRecord() {
            record.settings = data
        } else {
            context.insert(SettingsRecord(settings: data))
        }
    }

    /// The settings record marks the import as done. It is written in the same save as the rounds.
    private func importLegacySaveIfNeeded() throws {
        guard let legacyFile, try settingsRecord() == nil,
              let old = try LegacySave.load(from: legacyFile)
        else { return }
        for result in old.history {
            context.insert(try RoundRecord(result))
        }
        try put(old.settings)
        try context.save()
    }
}

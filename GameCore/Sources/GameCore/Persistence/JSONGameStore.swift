import Foundation

public struct JSONGameStore: GameStore {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public static var defaultFileURL: URL {
        URL.applicationSupportDirectory
            .appending(path: "MathRush", directoryHint: .isDirectory)
            .appending(path: "save.json")
    }

    /// A missing file is a fresh start. An unreadable one is moved aside first,
    /// so the next save cannot destroy the history in it.
    public func load() throws -> SaveData {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return SaveData() }
        let data = try Data(contentsOf: fileURL)
        do {
            return try JSONDecoder().decode(SaveData.self, from: data)
        } catch {
            let backup = fileURL.deletingPathExtension()
                .appendingPathExtension("damaged-\(UUID().uuidString).json")
            try FileManager.default.moveItem(at: fileURL, to: backup)
            throw error
        }
    }

    public func save(_ data: SaveData) throws {
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(data).write(to: fileURL, options: .atomic)
    }
}

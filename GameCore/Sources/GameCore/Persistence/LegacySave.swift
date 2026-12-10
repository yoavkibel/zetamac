import Foundation

enum LegacySave {
    /// `nil` when there is no file. An unreadable one is moved aside, so it is kept
    /// for repair and not retried on every launch.
    static func load(from url: URL) throws -> SaveData? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        let data = try Data(contentsOf: url)
        do {
            return try JSONDecoder().decode(SaveData.self, from: data)
        } catch {
            let backup = url.deletingPathExtension()
                .appendingPathExtension("damaged-\(UUID().uuidString).json")
            try FileManager.default.moveItem(at: url, to: backup)
            throw error
        }
    }
}

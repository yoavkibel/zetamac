public struct SaveData: Codable, Equatable, Sendable {
    public var version: Int
    public var settings: GameSettings
    public var history: [RoundResult]

    public init(version: Int = 1, settings: GameSettings = .standard, history: [RoundResult] = []) {
        self.version = version
        self.settings = settings
        self.history = history
    }
}

@MainActor
public protocol GameStore {
    /// History comes back oldest first.
    func load() throws -> SaveData
    func add(_ result: RoundResult) throws
    /// Saves the practice settings.
    func save(_ settings: GameSettings) throws
}

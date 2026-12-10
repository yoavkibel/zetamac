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

public protocol GameStore {
    func load() throws -> SaveData
    func save(_ data: SaveData) throws
}

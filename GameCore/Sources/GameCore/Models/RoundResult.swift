import Foundation

public struct RoundResult: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public let date: Date
    public let settings: GameSettings
    public let score: Int
    /// Seconds. `nil` when nothing was solved.
    public let fastestAnswer: TimeInterval?
    /// `nil` for a practice round.
    public let level: Int?

    public init(
        id: UUID = UUID(), date: Date, settings: GameSettings, score: Int,
        fastestAnswer: TimeInterval?, level: Int? = nil
    ) {
        self.id = id
        self.date = date
        self.settings = settings
        self.score = score
        self.fastestAnswer = fastestAnswer
        self.level = level
    }

    public var problemsPerMinute: Double {
        Double(score) * 60 / Double(settings.duration)
    }
}

import Foundation

public struct RoundResult: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public let date: Date
    public let settings: GameSettings
    public let score: Int
    /// Seconds. `nil` when nothing was solved.
    public let fastestAnswer: TimeInterval?

    public init(id: UUID = UUID(), date: Date, settings: GameSettings, score: Int, fastestAnswer: TimeInterval?) {
        self.id = id
        self.date = date
        self.settings = settings
        self.score = score
        self.fastestAnswer = fastestAnswer
    }

    public var problemsPerMinute: Double {
        Double(score) * 60 / Double(settings.duration)
    }

    public var stars: Int { Scoring.stars(for: score) }
}

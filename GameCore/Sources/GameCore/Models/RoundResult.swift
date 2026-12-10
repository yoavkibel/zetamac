import Foundation

public struct RoundResult: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public let date: Date
    public let settings: GameSettings
    public let score: Int
    /// Seconds. `nil` when nothing was solved.
    public let fastestAnswer: TimeInterval?
    /// `nil` for a training round.
    public let level: Int?
    /// Seconds it took to reach the level's target. `nil` when the clock ran out, for training,
    /// and for level rounds saved before levels ended at the target.
    public let finishTime: TimeInterval?

    public init(
        id: UUID = UUID(), date: Date, settings: GameSettings, score: Int,
        fastestAnswer: TimeInterval?, level: Int? = nil, finishTime: TimeInterval? = nil
    ) {
        self.id = id
        self.date = date
        self.settings = settings
        self.score = score
        self.fastestAnswer = fastestAnswer
        self.level = level
        self.finishTime = finishTime
    }

    public var problemsPerMinute: Double {
        Double(score) * 60 / (finishTime ?? Double(settings.duration))
    }
}

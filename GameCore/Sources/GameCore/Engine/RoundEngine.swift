import Foundation

/// The rules of one round. It never reads a clock: callers pass the current time,
/// measured on any monotonic scale, as long as it matches `startTime`.
public struct RoundEngine: Sendable {
    /// An answer this quick keeps the combo going.
    public static let comboWindow: Duration = .seconds(3)

    public private(set) var problem: Problem
    public private(set) var score = 0
    public private(set) var combo = 0
    public private(set) var fastestAnswer: Duration?
    /// How long it took to reach `target`. `nil` until then, and always for a round without one.
    public private(set) var finishTime: Duration?

    /// Reaching this score ends the round early.
    public let target: Int?

    private var generator: ProblemGenerator
    private let startTime: Duration
    private let endTime: Duration
    private var problemShownAt: Duration

    public var settings: GameSettings { generator.settings }

    public init(settings: GameSettings, seed: UInt64, startTime: Duration, target: Int? = nil) {
        self.target = target
        self.startTime = startTime
        var generator = ProblemGenerator(settings: settings, seed: seed)
        problem = generator.next()
        self.generator = generator
        endTime = startTime + .seconds(settings.duration)
        problemShownAt = startTime
    }

    public func remaining(at now: Duration) -> Duration {
        max(.zero, endTime - now)
    }

    public func isFinished(at now: Duration) -> Bool {
        finishTime != nil || now >= endTime
    }

    /// Call on every keystroke. Returns `true` if the input solved the problem,
    /// in which case the next problem is already in place.
    public mutating func submit(_ input: String, at now: Duration) -> Bool {
        guard !isFinished(at: now),
              input.trimmingCharacters(in: .whitespaces) == String(problem.answer)
        else { return false }

        let taken = now - problemShownAt
        score += 1
        combo = taken <= Self.comboWindow ? combo + 1 : 0
        fastestAnswer = min(fastestAnswer ?? taken, taken)
        problem = generator.next()
        problemShownAt = now
        if score == target { finishTime = now - startTime }
        return true
    }

    public func result(date: Date, level: Int? = nil) -> RoundResult {
        RoundResult(
            date: date,
            settings: settings,
            score: score,
            fastestAnswer: fastestAnswer.map { $0 / .seconds(1) },
            level: level,
            finishTime: finishTime.map { $0 / .seconds(1) }
        )
    }
}

public struct ProblemGenerator: Sendable {
    public let settings: GameSettings
    private let operations: [MathOperation]
    private var random: SeededGenerator

    /// `settings` must be valid.
    public init(settings: GameSettings, seed: UInt64) {
        precondition(settings.isValid, "invalid game settings")
        self.settings = settings
        // Set order changes between launches, so use the declaration order to stay reproducible.
        operations = MathOperation.allCases.filter(settings.enabled.contains)
        random = SeededGenerator(seed: seed)
    }

    public mutating func next() -> Problem {
        let operation = operations.randomElement(using: &random)!
        switch operation {
        case .add:
            let (a, b) = pick(settings.addLeft, settings.addRight)
            return Problem(lhs: a, rhs: b, operation: .add, answer: a + b)
        case .subtract:
            let (a, b) = pick(settings.addLeft, settings.addRight)
            return Problem(lhs: a + b, rhs: a, operation: .subtract, answer: b)
        case .multiply:
            let (a, b) = pick(settings.mulLeft, settings.mulRight)
            return Problem(lhs: a, rhs: b, operation: .multiply, answer: a * b)
        case .divide:
            let (a, b) = pick(settings.mulLeft, settings.mulRight)
            return Problem(lhs: a * b, rhs: a, operation: .divide, answer: b)
        }
    }

    private mutating func pick(_ left: IntRange, _ right: IntRange) -> (Int, Int) {
        let a = Int.random(in: left.min...left.max, using: &random)
        let b = Int.random(in: right.min...right.max, using: &random)
        return (a, b)
    }
}

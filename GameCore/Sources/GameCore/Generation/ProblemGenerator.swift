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
        if let special = settings.special { return Problem(expression(for: special)) }
        let operation = operations.randomElement(using: &random)!
        switch operation {
        case .add:
            let (a, b) = pick(settings.addLeft, settings.addRight)
            return Problem(.binary(.add, .number(a), .number(b)))
        case .subtract:
            let (a, b) = pick(settings.addLeft, settings.addRight)
            return Problem(.binary(.subtract, .number(a + b), .number(a)))
        case .multiply:
            let (a, b) = pick(settings.mulLeft, settings.mulRight)
            return Problem(.binary(.multiply, .number(a), .number(b)))
        case .divide:
            let (a, b) = pick(settings.mulLeft, settings.mulRight)
            return Problem(.binary(.divide, .number(a * b), .number(a)))
        }
    }

    private mutating func pick(_ left: IntRange, _ right: IntRange) -> (Int, Int) {
        (draw(left.min...left.max), draw(right.min...right.max))
    }

    private mutating func draw(_ range: ClosedRange<Int>) -> Int {
        Int.random(in: range, using: &random)
    }

    // MARK: Training-only types. Every answer is a positive whole number.

    private mutating func expression(for special: SpecialDrill) -> Expression {
        switch special {
        case .squares: .square(.number(draw(2...30)))
        case .roots: root(draw(2...30))
        case .parentheses: parentheses()
        case .orderOfOperations: orderOfOperations()
        case .gauntlet: gauntlet()
        }
    }

    private func root(_ answer: Int) -> Expression {
        .root(.number(answer * answer))
    }

    private mutating func sum(_ range: ClosedRange<Int>) -> Expression {
        let (a, b) = (draw(range), draw(range))
        return .binary(.add, .number(a), .number(b))
    }

    private mutating func product(_ left: ClosedRange<Int>, _ right: ClosedRange<Int>) -> Expression {
        let (a, b) = (draw(left), draw(right))
        return .binary(.multiply, .number(a), .number(b))
    }

    /// A division that comes out even.
    private mutating func quotient() -> Expression {
        let (divisor, answer) = (draw(2...12), draw(2...12))
        return .binary(.divide, .number(divisor * answer), .number(divisor))
    }

    private mutating func parentheses() -> Expression {
        switch draw(0...3) {
        case 0:
            return .binary(.multiply, sum(2...20), .number(draw(2...12)))
        case 1:
            let (small, gap, factor) = (draw(2...30), draw(2...20), draw(2...12))
            let difference = Expression.binary(.subtract, .number(small + gap), .number(small))
            return .binary(.multiply, .number(factor), difference)
        case 2:
            let (divisor, answer) = (draw(2...12), draw(2...20))
            let total = divisor * answer
            let part = draw(2...(total - 2))
            let sum = Expression.binary(.add, .number(part), .number(total - part))
            return .binary(.divide, sum, .number(divisor))
        default:
            let (divisor, answer, small) = (draw(2...12), draw(2...20), draw(2...50))
            let difference = Expression.binary(.subtract, .number(divisor * answer + small), .number(small))
            return .binary(.divide, difference, .number(divisor))
        }
    }

    /// No parentheses, so reading left to right gives the wrong answer.
    private mutating func orderOfOperations() -> Expression {
        switch draw(0...3) {
        case 0:
            let a = draw(2...50)
            return .binary(.add, .number(a), product(2...12, 2...12))
        case 1:
            let product = product(3...12, 3...12)
            return .binary(.subtract, product, .number(draw(2...(product.value - 1))))
        case 2:
            let division = quotient()
            return .binary(.subtract, .number(division.value + draw(2...50)), division)
        default:
            let first = product(2...12, 2...12)
            return .binary(.add, first, product(2...12, 2...12))
        }
    }

    private mutating func gauntlet() -> Expression {
        switch draw(0...3) {
        case 0:
            let first = root(draw(2...20))
            return .binary(.add, first, product(2...12, 2...12))
        case 1:
            let (a, b) = (draw(2...9), draw(2...20))
            let inner = Expression.binary(.add, .square(.number(a)), .number(b))
            return .binary(.multiply, inner, .number(draw(2...6)))
        case 2:
            let first = root(draw(2...15))
            return .binary(.multiply, first, sum(2...12))
        default:
            let square = Expression.square(.number(draw(6...20)))
            // Both factors are at most 6, and the square at least 36.
            let (b, c) = (draw(2...6), draw(2...5))
            return .binary(.subtract, square, .binary(.multiply, .number(b), .number(c)))
        }
    }
}

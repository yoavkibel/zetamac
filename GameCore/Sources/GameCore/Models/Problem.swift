/// The sum on screen. Its text and answer both come from `expression`, so they can't disagree.
public struct Problem: Equatable, Sendable {
    public let expression: Expression
    public let answer: Int

    public init(_ expression: Expression) {
        self.expression = expression
        answer = expression.value
    }

    public var text: String { expression.text }
}

public indirect enum Expression: Equatable, Sendable {
    case number(Int)
    case binary(MathOperation, Expression, Expression)
    case square(Expression)
    /// Only generated over perfect squares.
    case root(Expression)

    public var value: Int {
        switch self {
        case .number(let n): return n
        case .square(let inner): return inner.value * inner.value
        case .root(let inner): return Int(Double(inner.value).squareRoot().rounded())
        case .binary(let operation, let left, let right):
            let (a, b) = (left.value, right.value)
            switch operation {
            case .add: return a + b
            case .subtract: return a - b
            case .multiply: return a * b
            case .divide: return a / b
            }
        }
    }

    /// Written the usual way, with parentheses only where precedence needs them.
    public var text: String {
        switch self {
        case .number(let n): return String(n)
        case .square(let inner): return inner.grouped(below: Self.atom) + "²"
        case .root(let inner): return "√" + inner.grouped(below: Self.atom)
        case .binary(let operation, let left, let right):
            let own = precedence
            // The right side of − and ÷ needs them at equal precedence too: 9 − (4 + 1).
            let strictRight = operation == .subtract || operation == .divide
            return left.grouped(below: own) + " \(operation.symbol) "
                + right.grouped(below: strictRight ? own + 1 : own)
        }
    }

    private static let atom = 3

    private var precedence: Int {
        switch self {
        case .binary(.add, _, _), .binary(.subtract, _, _): 1
        case .binary(.multiply, _, _), .binary(.divide, _, _): 2
        case .number, .square, .root: Self.atom
        }
    }

    private func grouped(below limit: Int) -> String {
        precedence < limit ? "(\(text))" : text
    }
}

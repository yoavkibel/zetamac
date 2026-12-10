public struct Problem: Equatable, Sendable {
    public let lhs: Int
    public let rhs: Int
    public let operation: MathOperation
    public let answer: Int

    public init(lhs: Int, rhs: Int, operation: MathOperation, answer: Int) {
        self.lhs = lhs
        self.rhs = rhs
        self.operation = operation
        self.answer = answer
    }

    public var text: String { "\(lhs) \(operation.symbol) \(rhs)" }
}

/// Not called `Operation` because Foundation already has a type with that name.
public enum MathOperation: String, Codable, CaseIterable, Sendable {
    case add, subtract, multiply, divide

    public var symbol: String {
        switch self {
        case .add: "+"
        case .subtract: "−"
        case .multiply: "×"
        case .divide: "÷"
        }
    }
}

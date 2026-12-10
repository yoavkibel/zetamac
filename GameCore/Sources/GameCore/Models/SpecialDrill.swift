/// Problem types that only exist in training. They are kept apart from `MathOperation`
/// so they can never turn up in a level, which uses every operation.
public enum SpecialDrill: String, Codable, CaseIterable, Sendable {
    case squares, roots, parentheses, orderOfOperations, gauntlet
}

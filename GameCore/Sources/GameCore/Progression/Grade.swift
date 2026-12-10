/// A report-card letter for a pace, as a share of the pace that earns an A.
public enum Grade: Int, CaseIterable, Comparable, Sendable {
    case f, d, cMinus, c, cPlus, bMinus, b, bPlus, aMinus, a

    private static let thresholds: [Double] = [0, 0.3, 0.42, 0.5, 0.58, 0.66, 0.74, 0.82, 0.9, 1]

    public init(pace: Double, par: Double) {
        let share = pace / par
        self = Self.allCases.last { share >= Self.thresholds[$0.rawValue] } ?? .f
    }

    public var letter: String {
        ["F", "D", "C−", "C", "C+", "B−", "B", "B+", "A−", "A"][rawValue]
    }

    /// Below a C minus.
    public var isFailing: Bool { self < .cMinus }

    public static func < (lhs: Grade, rhs: Grade) -> Bool { lhs.rawValue < rhs.rawValue }
}

public struct IntRange: Codable, Hashable, Sendable {
    public var min: Int
    public var max: Int

    public init(_ min: Int, _ max: Int) {
        self.min = min
        self.max = max
    }

    /// Operands start at 1 so division never divides by zero.
    /// The upper limit keeps products far away from integer overflow.
    public static let allowed = 1...1_000_000

    public var isValid: Bool {
        min <= max && Self.allowed.contains(min) && Self.allowed.contains(max)
    }
}

public struct GameSettings: Codable, Hashable, Sendable {
    public var enabled: Set<MathOperation>
    /// Addition operands. Subtraction is addition reversed.
    public var addLeft: IntRange
    public var addRight: IntRange
    /// Multiplication operands. Division is multiplication reversed.
    public var mulLeft: IntRange
    public var mulRight: IntRange
    /// Round length in seconds.
    public var duration: Int
    /// A training-only problem type, which replaces the operations and ranges.
    /// Optional, so rounds saved without it still decode.
    public var special: SpecialDrill?

    public init(
        enabled: Set<MathOperation> = Set(MathOperation.allCases),
        addLeft: IntRange = IntRange(2, 100),
        addRight: IntRange = IntRange(2, 100),
        mulLeft: IntRange = IntRange(2, 12),
        mulRight: IntRange = IntRange(2, 100),
        duration: Int = 120,
        special: SpecialDrill? = nil
    ) {
        self.enabled = enabled
        self.addLeft = addLeft
        self.addRight = addRight
        self.mulLeft = mulLeft
        self.mulRight = mulRight
        self.duration = duration
        self.special = special
    }

    public static let standard = GameSettings()

    public var usesAdditionRanges: Bool { !enabled.isDisjoint(with: [.add, .subtract]) }
    public var usesMultiplicationRanges: Bool { !enabled.isDisjoint(with: [.multiply, .divide]) }

    public var isValid: Bool {
        (special != nil || !enabled.isEmpty) && duration > 0
            && [addLeft, addRight, mulLeft, mulRight].allSatisfy(\.isValid)
    }

    /// True when two rounds are comparable. Ranges that no enabled operation uses are ignored.
    public func hasSameRules(as other: GameSettings) -> Bool {
        guard special == other.special, duration == other.duration else { return false }
        if special != nil { return true }
        guard enabled == other.enabled else { return false }
        if usesAdditionRanges, addLeft != other.addLeft || addRight != other.addRight { return false }
        if usesMultiplicationRanges, mulLeft != other.mulLeft || mulRight != other.mulRight { return false }
        return true
    }
}

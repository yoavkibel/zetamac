/// One stop on the map: a single round with a score to reach.
public struct Level: Equatable, Identifiable, Sendable {
    public let number: Int
    public let target: Int

    public var id: Int { number }
    public var twoStarScore: Int { target + 5 }
    public var threeStarScore: Int { target + 10 }

    public init(number: Int, target: Int) {
        self.number = number
        self.target = target
    }

    /// 0 means the level was not completed.
    public func stars(for score: Int) -> Int {
        if score >= threeStarScore { return 3 }
        if score >= twoStarScore { return 2 }
        return score >= target ? 1 : 0
    }
}

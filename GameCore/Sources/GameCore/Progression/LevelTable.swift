/// The level config. Change the numbers here to rebalance the game.
public struct LevelTable: Equatable, Sendable {
    public static let count = 30
    public static let firstTarget = 15
    public static let targetStep = 2

    public let levels: [Level]

    /// `levels` must be numbered 1, 2, 3 and so on.
    public init(levels: [Level]) {
        precondition(!levels.isEmpty && levels.map(\.number) == Array(1...levels.count), "bad level numbering")
        self.levels = levels
    }

    public static let standard = LevelTable(levels: (1...count).map {
        Level(number: $0, target: firstTarget + targetStep * ($0 - 1))
    })

    public func level(_ number: Int) -> Level? {
        levels.indices.contains(number - 1) ? levels[number - 1] : nil
    }
}

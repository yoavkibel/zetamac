/// The career ladder. Every five levels is a promotion.
public enum Rank: Int, CaseIterable, Sendable {
    case freshman = 1, mathClubKid, summerIntern, analyst, quant, hedgeFundManager

    public static let levelsPerRank = 5

    /// The rank held while `level` is the current one.
    public init(level: Int) {
        let number = (max(1, level) - 1) / Self.levelsPerRank + 1
        self = Rank(rawValue: number) ?? .hedgeFundManager
    }

    public var firstLevel: Int { (rawValue - 1) * Self.levelsPerRank + 1 }
    public var next: Rank? { Rank(rawValue: rawValue + 1) }
    public var previous: Rank? { Rank(rawValue: rawValue - 1) }

    public var title: String {
        switch self {
        case .freshman: "Freshman"
        case .mathClubKid: "Math club kid"
        case .summerIntern: "Summer intern"
        case .analyst: "Analyst"
        case .quant: "Quant / PM"
        case .hedgeFundManager: "Hedge fund manager"
        }
    }

    public var tagline: String {
        switch self {
        case .freshman: "Taped glasses and a grudge."
        case .mathClubKid: "Corrects the professor."
        case .summerIntern: "Would sell you for a return offer."
        case .analyst: "Vest. Matcha. No soul."
        case .quant: "\"So what's your edge?\""
        case .hedgeFundManager: "Shorted their own mother."
        }
    }
}

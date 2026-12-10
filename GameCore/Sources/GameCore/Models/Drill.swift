/// A ready-made training round. Only the length is the player's choice.
public struct Drill: Identifiable, Equatable, Sendable {
    public enum Category: CaseIterable, Sendable {
        case fundamentals, advanced, multiStep
    }

    public static let durations = [30, 60, 120]

    public let title: String
    public let detail: String
    public let category: Category
    /// Problems per minute that earn an A.
    public let parPace: Double
    private let rules: GameSettings

    public var id: String { title }

    public func settings(duration: Int) -> GameSettings {
        var settings = rules
        settings.duration = duration
        return settings
    }

    /// True for a round played under this drill's rules, whatever its length.
    public func matches(_ settings: GameSettings) -> Bool {
        self.settings(duration: settings.duration).hasSameRules(as: settings)
    }

    public static let all: [Drill] = [
        Drill("Mixed", "All four, standard ranges", .fundamentals, par: 30, .standard),
        Drill("Addition", "(2–100) + (2–100)", .fundamentals, par: 36, GameSettings(enabled: [.add])),
        Drill("Subtraction", "Addition in reverse", .fundamentals, par: 32, GameSettings(enabled: [.subtract])),
        Drill("Times tables", "(2–12) × (2–12)", .fundamentals, par: 48,
              GameSettings(enabled: [.multiply], mulRight: IntRange(2, 12))),
        Drill("Multiplication", "(2–12) × (2–100)", .fundamentals, par: 24, GameSettings(enabled: [.multiply])),
        Drill("Division", "Multiplication in reverse", .fundamentals, par: 28, GameSettings(enabled: [.divide])),
        special("Squares", "2² to 30²", .advanced, par: 28, .squares),
        special("Roots", "√4 to √900", .advanced, par: 36, .roots),
        special("Parentheses", "(7 + 8) × 6", .multiStep, par: 16, .parentheses),
        special("Order of ops", "7 + 8 × 6", .multiStep, par: 16, .orderOfOperations),
        special("Gauntlet", "√196 + 3 × 12", .multiStep, par: 12, .gauntlet),
    ]

    /// The drill with these rules, whatever the length.
    public static func matching(_ settings: GameSettings) -> Drill? {
        all.first { $0.matches(settings) }
    }

    /// The name of that drill, or "Custom".
    public static func title(for settings: GameSettings) -> String {
        matching(settings)?.title ?? "Custom"
    }

    private init(_ title: String, _ detail: String, _ category: Category, par: Double, _ rules: GameSettings) {
        self.title = title
        self.detail = detail
        self.category = category
        parPace = par
        self.rules = rules
    }

    private static func special(
        _ title: String, _ detail: String, _ category: Category, par: Double, _ type: SpecialDrill
    ) -> Drill {
        Drill(title, detail, category, par: par, GameSettings(enabled: [], special: type))
    }
}

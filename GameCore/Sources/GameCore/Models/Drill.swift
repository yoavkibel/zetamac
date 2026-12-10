/// A ready-made training round. Only the length is the player's choice.
public struct Drill: Identifiable, Equatable, Sendable {
    public static let durations = [30, 60, 120]

    public let title: String
    public let detail: String
    private let rules: GameSettings

    public var id: String { title }

    public func settings(duration: Int) -> GameSettings {
        var settings = rules
        settings.duration = duration
        return settings
    }

    public static let all: [Drill] = [
        Drill(title: "Mixed", detail: "All four, standard ranges", rules: .standard),
        Drill(title: "Addition", detail: "(2–100) + (2–100)", rules: GameSettings(enabled: [.add])),
        Drill(title: "Subtraction", detail: "Addition in reverse", rules: GameSettings(enabled: [.subtract])),
        Drill(title: "Times tables", detail: "(2–12) × (2–12)",
              rules: GameSettings(enabled: [.multiply], mulRight: IntRange(2, 12))),
        Drill(title: "Multiplication", detail: "(2–12) × (2–100)", rules: GameSettings(enabled: [.multiply])),
        Drill(title: "Division", detail: "Multiplication in reverse", rules: GameSettings(enabled: [.divide])),
    ]

    /// The name of the drill with these rules, whatever the length, or "Custom".
    public static func title(for settings: GameSettings) -> String {
        all.first { $0.settings(duration: settings.duration).hasSameRules(as: settings) }?.title ?? "Custom"
    }
}

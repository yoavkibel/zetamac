public enum Scoring {
    public static func personalBest(for settings: GameSettings, in history: [RoundResult]) -> Int? {
        history.lazy
            .filter { $0.settings.hasSameRules(as: settings) }
            .map(\.score)
            .max()
    }
}

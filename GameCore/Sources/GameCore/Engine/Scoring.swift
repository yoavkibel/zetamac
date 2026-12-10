public enum Scoring {
    public static let twoStarScore = 30
    public static let threeStarScore = 50

    public static func stars(for score: Int) -> Int {
        if score >= threeStarScore { return 3 }
        if score >= twoStarScore { return 2 }
        return 1
    }

    public static func personalBest(for settings: GameSettings, in history: [RoundResult]) -> Int? {
        history.lazy
            .filter { $0.settings.hasSameRules(as: settings) }
            .map(\.score)
            .max()
    }
}

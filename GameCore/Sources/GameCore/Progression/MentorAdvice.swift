/// What Marty, the senior PM, says. He is not nice.
public struct MentorAdvice: Equatable, Sendable {
    public enum Mood: Sendable {
        case idle, happy, encouraging
    }

    public let message: String
    public let mood: Mood

    public static func make(progress: LevelProgress, summary: GameModel.Summary?) -> MentorAdvice {
        let current = progress.currentLevel
        if let summary, let level = summary.level {
            let score = summary.result.score
            if summary.completedNewLevel {
                return MentorAdvice(message: cleared(level, progress: progress), mood: .happy)
            }
            let short = level.target - score
            if short > 0 {
                let jabs = short <= 5
                    ? ["Close only counts in unpaid internships.", "So near. So very you."]
                    : ["Have you considered marketing?", "My intern does better between coffee runs."]
                return MentorAdvice(
                    message: "\(score)? \(short) short of level \(level.number). \(jabs[score % jabs.count])",
                    mood: .encouraging)
            }
        }
        if progress.isMapComplete {
            return MentorAdvice(
                message: "You run the fund now. Still missing stars, though. Pathetic, boss.", mood: .happy)
        }
        if progress.xp == 0 {
            return MentorAdvice(
                message: "Fresh meat. Score \(current.target) to clear level 1. Typos are free, lucky for you.",
                mood: .idle)
        }
        let openings = [
            "I've seen vending machines manage it.",
            "A child could. A child did.",
            "Try not to embarrass me.",
        ]
        return MentorAdvice(
            message: "Level \(current.number) wants \(current.target). \(openings[progress.xp % openings.count])",
            mood: .idle)
    }

    /// What he says about a promotion into `rank`.
    public static func promotion(to rank: Rank) -> String {
        "Promoted to \(rank.title.lowercased()). Clearly a clerical error."
    }

    private static func cleared(_ level: Level, progress: LevelProgress) -> String {
        if progress.isMapComplete {
            return "Hedge fund manager. I hate that you made it."
        }
        let rank = Rank(level: progress.currentLevel.number)
        if rank != Rank(level: level.number) {
            return promotion(to: rank)
        }
        return "Level \(level.number) cleared. Don't get excited. Next target: \(progress.currentLevel.target)."
    }
}

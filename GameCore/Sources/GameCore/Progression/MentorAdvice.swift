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

    /// What he says on the Training page.
    public static func training(_ transcript: Transcript) -> MentorAdvice {
        let drill = transcript.assigned
        if let grade = transcript.grade(for: drill) {
            if grade == .a {
                return MentorAdvice(message: "A in everything. Go outside. You won't know how.", mood: .happy)
            }
            return MentorAdvice(
                message: "\(grade.letter) in \(drill.title.lowercased()). I've seen better from a broken printer. Sit down.",
                mood: .encouraging)
        }
        if transcript.grades.isEmpty {
            return MentorAdvice(
                message: "After hours. Good. Fewer witnesses. Start with \(drill.title.lowercased()).", mood: .idle)
        }
        return MentorAdvice(
            message: "You've never tried \(drill.title.lowercased()). I can guess how it goes.", mood: .idle)
    }

    /// What he says about a finished training round.
    public static func drillResult(_ summary: GameModel.Summary) -> MentorAdvice {
        let result = summary.result
        if result.score == 0 {
            return MentorAdvice(message: "Zero. Were you napping on the desk?", mood: .encouraging)
        }
        guard let drill = Drill.matching(result.settings) else {
            return MentorAdvice(
                message: "\(result.score) on rules you wrote yourself. Bold to grade your own homework.", mood: .idle)
        }
        let grade = Grade(pace: result.problemsPerMinute, par: drill.parPace)
        let line: String
        switch grade {
        case .a, .aMinus: line = "Annoyingly good. Don't tell anyone I said that."
        case .bPlus, .b, .bMinus: line = "Adequate. Nobody gets a bonus for adequate."
        case .cPlus, .c, .cMinus: line = "The cleaning crew was checking your work. They winced."
        case .d, .f: line = "Burn the scratch paper. Leave no evidence."
        }
        return MentorAdvice(
            message: "\(grade.letter). \(line)", mood: grade >= .bMinus ? .happy : .encouraging)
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

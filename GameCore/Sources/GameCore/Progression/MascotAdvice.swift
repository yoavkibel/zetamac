/// What the mascot says on the map.
public struct MascotAdvice: Equatable, Sendable {
    public enum Mood: Sendable {
        case idle, happy, encouraging
    }

    public let message: String
    public let mood: Mood

    public static func make(progress: LevelProgress, summary: GameModel.Summary?) -> MascotAdvice {
        let current = progress.currentLevel
        if let summary, let level = summary.level {
            if summary.completedNewLevel {
                return progress.isMapComplete
                    ? MascotAdvice(message: "You finished the whole map!", mood: .happy)
                    : MascotAdvice(message: "Level \(level.number) done! Next target: \(current.target).", mood: .happy)
            }
            let short = level.target - summary.result.score
            if short > 0 {
                let opening = short <= 5 ? "So close! " : "Keep going! "
                return MascotAdvice(message: opening + "\(short) more to clear level \(level.number).", mood: .encouraging)
            }
        }
        if progress.isMapComplete {
            return MascotAdvice(message: "Map complete. Go back for three stars!", mood: .happy)
        }
        if progress.xp == 0 {
            return MascotAdvice(message: "Score \(current.target) to clear level 1. No penalty for typos!", mood: .idle)
        }
        let next = current.number + 1
        let goal = next <= progress.table.levels.count ? "unlock level \(next)" : "finish the map"
        return MascotAdvice(message: "Score \(current.target) to \(goal)!", mood: .idle)
    }
}

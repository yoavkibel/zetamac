import Foundation

/// Everything the map shows, computed from the rounds played so there is no counter to keep in sync.
public struct LevelProgress: Equatable, Sendable {
    public let table: LevelTable
    /// Total correct answers ever, practice included.
    public let xp: Int
    /// Best score per level number.
    public let bestScores: [Int: Int]
    /// Fastest time to the target per level number, in seconds.
    public let bestTimes: [Int: TimeInterval]
    private let bestStars: [Int: Int]
    /// The first level not completed, or the last level once all are done.
    public let currentLevel: Level
    public let isMapComplete: Bool

    public init(history: [RoundResult], table: LevelTable = .standard) {
        var xp = 0
        var best: [Int: Int] = [:]
        var times: [Int: TimeInterval] = [:]
        var stars: [Int: Int] = [:]
        for result in history {
            xp += result.score
            if let level = result.level {
                best[level] = max(best[level] ?? 0, result.score)
                if let time = result.finishTime {
                    times[level] = min(times[level] ?? time, time)
                }
                if let earned = table.level(level)?.stars(for: result) {
                    stars[level] = max(stars[level] ?? 0, earned)
                }
            }
        }
        let next = table.levels.first { (best[$0.number] ?? 0) < $0.target }
        self.table = table
        self.xp = xp
        bestScores = best
        bestTimes = times
        bestStars = stars
        currentLevel = next ?? table.levels[table.levels.count - 1]
        isMapComplete = next == nil
    }

    public var rank: Rank { Rank(level: currentLevel.number) }

    public func stars(on level: Level) -> Int {
        bestStars[level.number] ?? 0
    }

    public func isCompleted(_ level: Level) -> Bool {
        stars(on: level) > 0
    }

    public func isUnlocked(_ level: Level) -> Bool {
        level.number <= currentLevel.number || isCompleted(level)
    }

    /// How far the best score on the current level is toward its target, from 0 to 1.
    public var currentLevelFraction: Double {
        min(1, Double(bestScores[currentLevel.number] ?? 0) / Double(currentLevel.target))
    }
}

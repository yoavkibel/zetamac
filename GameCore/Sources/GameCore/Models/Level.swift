import Foundation

/// One stop on the map: a score to reach before the clock runs out. Reaching it ends the round,
/// and the faster that happens the more stars it earns.
public struct Level: Equatable, Identifiable, Sendable {
    public let number: Int
    public let target: Int

    public var id: Int { number }

    /// Finishing within this many seconds earns two stars.
    public var twoStarTime: Int { timeLimit(extra: 5) }
    /// Finishing within this many seconds earns three stars.
    public var threeStarTime: Int { timeLimit(extra: 10) }

    public init(number: Int, target: Int) {
        self.number = number
        self.target = target
    }

    /// 0 means the level was not completed.
    public func stars(for result: RoundResult) -> Int {
        guard result.score >= target else { return 0 }
        if let time = result.finishTime {
            if time <= Double(threeStarTime) { return 3 }
            return time <= Double(twoStarTime) ? 2 : 1
        }
        // A round from before levels ended at the target: it ran the full time, so score decides.
        if result.score >= target + 10 { return 3 }
        return result.score >= target + 5 ? 2 : 1
    }

    /// The time the target takes at the pace that would solve `extra` more in a full round.
    private func timeLimit(extra: Int) -> Int {
        GameSettings.standard.duration * target / (target + extra)
    }
}

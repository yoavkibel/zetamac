import Foundation
import Testing
@testable import GameCore

private func result(_ score: Int, _ settings: GameSettings = .standard) -> RoundResult {
    RoundResult(date: Date(timeIntervalSince1970: 0), settings: settings, score: score, fastestAnswer: 1)
}

@Suite struct ScoringTests {
    @Test func personalBestIsPerRuleSet() {
        let addOnly = GameSettings(enabled: [.add])
        let history = [result(40), result(90, addOnly), result(35)]
        #expect(Scoring.personalBest(for: .standard, in: history) == 40)
        #expect(Scoring.personalBest(for: addOnly, in: history) == 90)
        #expect(Scoring.personalBest(for: GameSettings(enabled: [.divide]), in: history) == nil)
    }

    @Test func unusedRangesDoNotSplitPersonalBest() {
        let a = GameSettings(enabled: [.add])
        let b = GameSettings(enabled: [.add], mulLeft: IntRange(3, 9))
        #expect(a.hasSameRules(as: b))
    }
}

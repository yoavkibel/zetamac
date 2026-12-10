import Testing
@testable import GameCore

@Suite struct RankTests {
    @Test(arguments: [
        (1, Rank.freshman), (5, .freshman), (6, .mathClubKid), (16, .analyst), (26, .hedgeFundManager),
        (30, .hedgeFundManager),
    ])
    func everyFiveLevelsIsAPromotion(level: Int, rank: Rank) {
        #expect(Rank(level: level) == rank)
    }

    @Test func theLadderCoversTheWholeMap() {
        #expect(Rank.allCases.count * Rank.levelsPerRank == LevelTable.count)
    }
}

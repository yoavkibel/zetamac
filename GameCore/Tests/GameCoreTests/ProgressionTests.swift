import Foundation
import Testing
@testable import GameCore

private func result(
    _ score: Int, level: Int? = nil, day: Int = 0, time: TimeInterval? = nil
) -> RoundResult {
    RoundResult(
        date: Date(timeIntervalSince1970: Double(day) * 86_400 + 43_200),
        settings: .standard, score: score, fastestAnswer: 1, level: level, finishTime: time)
}

private var utc: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar
}

@Suite struct LevelTests {
    @Test func standardTable() {
        let table = LevelTable.standard
        #expect(table.levels.count == 30)
        #expect(table.level(1)?.target == 15)
        #expect(table.level(2)?.target == 17)
        #expect(table.level(30)?.target == 73)
        #expect(table.level(0) == nil)
        #expect(table.level(31) == nil)
    }

    @Test(arguments: [(119.9, 1), (90.1, 1), (90, 2), (72.5, 2), (72, 3), (30, 3)])
    func starsForSpeed(time: TimeInterval, expected: Int) {
        let level = Level(number: 1, target: 15)
        #expect(level.twoStarTime == 90 && level.threeStarTime == 72)
        #expect(level.stars(for: result(15, level: 1, time: time)) == expected)
    }

    @Test(arguments: [(14, 0), (15, 1), (19, 1), (20, 2), (24, 2), (25, 3)])
    func fullLengthRoundsKeepTheirScoreStars(score: Int, expected: Int) {
        #expect(Level(number: 1, target: 15).stars(for: result(score, level: 1)) == expected)
    }

    @Test func theBestRoundDecidesTheStars() {
        let progress = LevelProgress(history: [
            result(15, level: 1, time: 60), result(15, level: 1, time: 100),
        ])
        #expect(progress.stars(on: LevelTable.standard.levels[0]) == 3)
        #expect(progress.bestTimes[1] == 60)
    }

    @Test func hittingTheTargetUnlocksTheNextLevel() throws {
        let table = LevelTable.standard
        let two = try #require(table.level(2))

        let short = LevelProgress(history: [result(14, level: 1)])
        #expect(short.currentLevel.number == 1)
        #expect(!short.isUnlocked(two))
        #expect(short.currentLevelFraction == 14.0 / 15.0)

        let cleared = LevelProgress(history: [result(14, level: 1), result(15, level: 1)])
        #expect(cleared.currentLevel.number == 2)
        #expect(cleared.isUnlocked(two))
        #expect(cleared.stars(on: table.levels[0]) == 1)
        #expect(cleared.xp == 29)
    }

    @Test func practiceEarnsXPButClearsNothing() {
        let progress = LevelProgress(history: [result(90)])
        #expect(progress.xp == 90)
        #expect(progress.currentLevel.number == 1)
    }

    @Test func finishingEveryLevelCompletesTheMap() {
        let progress = LevelProgress(history: (1...30).map { result(100, level: $0) })
        #expect(progress.isMapComplete)
        #expect(progress.currentLevel.number == 30)
        #expect(progress.currentLevelFraction == 1)
    }
}

@Suite struct DailyStreakTests {
    private func length(_ days: [Int], today: Int) -> Int {
        DailyStreak.length(
            dates: days.map { result(1, day: $0).date },
            now: result(1, day: today).date, calendar: utc)
    }

    @Test func countsConsecutiveDays() {
        #expect(length([], today: 10) == 0)
        #expect(length([10, 10], today: 10) == 1)
        #expect(length([8, 9, 10], today: 10) == 3)
        #expect(length([7, 9, 10], today: 10) == 2)
    }

    @Test func survivesUntilTheEndOfTheNextDay() {
        #expect(length([8, 9], today: 10) == 2)
        #expect(length([8, 9], today: 11) == 0)
    }

    @Test func daylightSavingDoesNotBreakIt() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "America/New_York"))
        func noon(_ month: Int, _ day: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
        }
        // Clocks jump forward on 8 March 2026.
        let dates = [noon(3, 7), noon(3, 8), noon(3, 9)]
        #expect(DailyStreak.length(dates: dates, now: noon(3, 9), calendar: calendar) == 3)
    }
}

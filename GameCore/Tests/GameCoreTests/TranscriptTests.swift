import Foundation
import Testing
@testable import GameCore

private let today = Date(timeIntervalSince1970: 1_000_000)

private func round(
    _ title: String, score: Int, duration: Int = 60, date: Date = today, level: Int? = nil
) -> RoundResult {
    let drill = Drill.all.first { $0.title == title }!
    return RoundResult(
        date: date, settings: drill.settings(duration: duration), score: score,
        fastestAnswer: 1, level: level)
}

private func transcript(_ history: [RoundResult]) -> Transcript {
    Transcript(history: history, now: today, calendar: .current)
}

private func drill(_ title: String) -> Drill {
    Drill.all.first { $0.title == title }!
}

@Suite struct TranscriptTests {
    @Test func gradesFollowTheBestPaceAtAnyLength() {
        // Division's par is 28 a minute.
        let report = transcript([
            round("Division", score: 10), round("Division", score: 56, duration: 120),
        ])
        #expect(report.grade(for: drill("Division")) == .a)
        #expect(report.grade(for: drill("Roots")) == nil)
        #expect(Grade(pace: 0, par: 28) == .f)
        #expect(Grade(pace: 14, par: 28) == .c)
    }

    @Test func levelRoundsDoNotGradeDrills() {
        let report = transcript([round("Mixed", score: 40, duration: 120, level: 3)])
        #expect(report.grades.isEmpty)
        #expect(report.solvedToday == 0)
    }

    @Test func assignsTheWeakestThenSomethingNew() {
        #expect(transcript([]).assigned.title == "Mixed")
        #expect(transcript([round("Addition", score: 36), round("Division", score: 8)]).assigned.title == "Division")
        #expect(transcript([round("Mixed", score: 30)]).assigned.title == "Addition")
    }

    @Test func countsOnlyTodaysTraining() {
        let yesterday = today.addingTimeInterval(-86_400)
        let report = transcript([round("Roots", score: 7), round("Roots", score: 9, date: yesterday)])
        #expect(report.solvedToday == 7)
    }
}

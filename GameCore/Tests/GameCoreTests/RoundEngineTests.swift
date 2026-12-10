import Foundation
import Testing
@testable import GameCore

private func engine() -> RoundEngine {
    RoundEngine(settings: .standard, seed: 5, startTime: .seconds(1000))
}

@Suite struct RoundEngineTests {
    @Test func timerEndsAt120Seconds() {
        let round = engine()
        #expect(round.remaining(at: .seconds(1000)) == .seconds(120))
        #expect(!round.isFinished(at: .milliseconds(1_119_999)))
        #expect(round.isFinished(at: .seconds(1120)))
        #expect(round.remaining(at: .seconds(5000)) == .zero)
    }

    @Test func reachingTheTargetEndsTheRound() {
        var round = RoundEngine(settings: .standard, seed: 5, startTime: .seconds(1000), target: 2)
        for time in [1010, 1030] {
            let solved = round.submit(String(round.problem.answer), at: .seconds(time))
            #expect(solved)
        }
        #expect(round.isFinished(at: .seconds(1030)))
        let extra = round.submit(String(round.problem.answer), at: .seconds(1031))
        #expect(!extra)
        let result = round.result(date: Date(), level: 1)
        #expect(result.score == 2 && result.finishTime == 30)
        #expect(result.problemsPerMinute == 4)
    }

    @Test func answersAfterTheEndDoNotCount() {
        var round = engine()
        let answer = String(round.problem.answer)
        let late = round.submit(answer, at: .seconds(1120))
        #expect(!late)
        #expect(round.score == 0)
    }

    @Test func correctAnswerAdvances() {
        var round = engine()
        let first = round.problem
        let solved = round.submit(String(first.answer), at: .seconds(1001))
        #expect(solved)
        #expect(round.score == 1)
        #expect(round.problem != first)
    }

    @Test func wrongAndPartialInputCostNothing() {
        var round = engine()
        let first = round.problem
        for input in ["", "abc", "\(first.answer)0", "-\(first.answer)", "0\(first.answer)"] {
            let solved = round.submit(input, at: .seconds(1001))
            #expect(!solved)
        }
        #expect(round.score == 0)
        #expect(round.problem == first)
    }

    @Test func tracksFastestAnswerAndCombo() {
        var round = engine()
        var time = Duration.seconds(1000)
        func solve(after seconds: Double) {
            time += .seconds(seconds)
            let solved = round.submit(String(round.problem.answer), at: time)
            #expect(solved)
        }
        solve(after: 2)
        solve(after: 0.5)
        #expect(round.combo == 2)
        solve(after: 5)
        #expect(round.combo == 0)
        #expect(round.result(date: Date()).fastestAnswer == 0.5)
        #expect(round.result(date: Date()).problemsPerMinute == 1.5)
    }
}

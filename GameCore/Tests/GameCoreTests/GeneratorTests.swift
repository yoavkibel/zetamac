import Testing
@testable import GameCore

private func problems(_ operation: MathOperation, count: Int = 20_000) -> [Problem] {
    var generator = ProblemGenerator(settings: GameSettings(enabled: [operation]), seed: 42)
    return (0..<count).map { _ in generator.next() }
}

/// The parts of a one-operation problem.
private extension Problem {
    var parts: (operation: MathOperation, lhs: Int, rhs: Int)? {
        guard case .binary(let operation, .number(let lhs), .number(let rhs)) = expression else { return nil }
        return (operation, lhs, rhs)
    }

    var lhs: Int { parts!.lhs }
    var rhs: Int { parts!.rhs }
    var operation: MathOperation { parts!.operation }
}

/// Every step must stay a positive whole number, so nobody has to type a minus or a decimal.
private func isClean(_ expression: Expression) -> Bool {
    switch expression {
    case .number(let n): n > 0
    case .square(let inner): isClean(inner)
    case .root(let inner): isClean(inner) && expression.value * expression.value == inner.value
    case .binary(let operation, let left, let right):
        isClean(left) && isClean(right) && expression.value > 0
            && (operation != .divide || left.value % right.value == 0)
    }
}

@Suite struct GeneratorTests {
    @Test(arguments: SpecialDrill.allCases)
    func trainingTypesOnlyUsePositiveWholeNumbers(type: SpecialDrill) {
        var generator = ProblemGenerator(settings: GameSettings(enabled: [], special: type), seed: 11)
        for _ in 0..<20_000 {
            let problem = generator.next()
            #expect(isClean(problem.expression), "\(problem.text)")
        }
    }

    @Test func levelsNeverSeeTrainingTypes() {
        #expect(GameSettings.standard.special == nil)
        var generator = ProblemGenerator(settings: .standard, seed: 8)
        for _ in 0..<5_000 {
            let problem = generator.next()
            #expect(problem.parts != nil, "\(problem.text)")
        }
    }

    @Test func parenthesesAppearOnlyWherePrecedenceNeedsThem() {
        let sum = Expression.binary(.add, .number(7), .number(8))
        let product = Expression.binary(.multiply, .number(8), .number(6))
        #expect(Expression.binary(.multiply, sum, .number(6)).text == "(7 + 8) × 6")
        #expect(Expression.binary(.add, .number(7), product).text == "7 + 8 × 6")
        #expect(Expression.binary(.subtract, .number(20), sum).text == "20 − (7 + 8)")
        #expect(Expression.square(sum).text == "(7 + 8)²")
        #expect(Expression.root(.number(196)).text == "√196")
        #expect(Expression.root(.number(196)).value == 14)
    }

    @Test func additionStaysInRange() {
        let all = problems(.add)
        #expect(all.allSatisfy { (2...100).contains($0.lhs) && (2...100).contains($0.rhs) })
        #expect(all.allSatisfy { $0.answer == $0.lhs + $0.rhs })
        #expect(all.map(\.lhs).min() == 2)
        #expect(all.map(\.lhs).max() == 100)
    }

    @Test func subtractionReversesAdditionAndIsNeverNegative() {
        for p in problems(.subtract) {
            #expect(p.answer >= 0)
            #expect(p.lhs - p.rhs == p.answer)
            #expect((2...100).contains(p.rhs))
            #expect((2...100).contains(p.answer))
        }
    }

    @Test func multiplicationStaysInRange() {
        let all = problems(.multiply)
        #expect(all.allSatisfy { (2...12).contains($0.lhs) && (2...100).contains($0.rhs) })
        #expect(all.allSatisfy { $0.answer == $0.lhs * $0.rhs })
        #expect(all.map(\.lhs).max() == 12)
        #expect(all.map(\.rhs).max() == 100)
    }

    @Test func divisionIsAlwaysWhole() {
        for p in problems(.divide) {
            #expect(p.lhs % p.rhs == 0)
            #expect(p.lhs / p.rhs == p.answer)
            #expect((2...12).contains(p.rhs))
            #expect((2...100).contains(p.answer))
        }
    }

    @Test func customRangesApply() {
        let settings = GameSettings(enabled: [.multiply], mulLeft: IntRange(7, 7), mulRight: IntRange(1, 3))
        var generator = ProblemGenerator(settings: settings, seed: 1)
        for _ in 0..<500 {
            let p = generator.next()
            #expect(p.lhs == 7 && (1...3).contains(p.rhs))
        }
    }

    @Test func onlyEnabledOperationsAppearAndAllDo() {
        var generator = ProblemGenerator(settings: GameSettings(enabled: [.add, .divide]), seed: 3)
        let seen = Set((0..<500).map { _ in generator.next().operation })
        #expect(seen == [.add, .divide])
    }

    @Test func sameSeedGivesSameProblems() {
        var a = ProblemGenerator(settings: .standard, seed: 99)
        var b = ProblemGenerator(settings: .standard, seed: 99)
        var c = ProblemGenerator(settings: .standard, seed: 100)
        let first = (0..<50).map { _ in a.next() }
        #expect(first == (0..<50).map { _ in b.next() })
        #expect(first != (0..<50).map { _ in c.next() })
    }

    @Test func invalidSettingsAreRejected() {
        #expect(!GameSettings(enabled: []).isValid)
        #expect(!GameSettings(mulLeft: IntRange(0, 12)).isValid)
        #expect(!GameSettings(addLeft: IntRange(10, 2)).isValid)
        #expect(!GameSettings(addRight: IntRange(2, 2_000_000)).isValid)
        #expect(GameSettings.standard.isValid)
    }
}

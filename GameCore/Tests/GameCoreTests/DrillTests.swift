import Testing
@testable import GameCore

@Suite struct DrillTests {
    @Test(arguments: Drill.all, Drill.durations)
    func everyDrillIsPlayableAndKeepsItsName(drill: Drill, duration: Int) {
        let settings = drill.settings(duration: duration)
        #expect(settings.isValid)
        #expect(settings.duration == duration)
        #expect(Drill.title(for: settings) == drill.title)
    }

    @Test func otherRulesAreCustom() {
        #expect(Drill.title(for: GameSettings(enabled: [.add], addLeft: IntRange(2, 9))) == "Custom")
    }
}

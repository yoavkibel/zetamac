import Foundation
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

    @Test func roundsSavedBeforeTrainingTypesStillDecode() throws {
        // `GameSettings` exactly as earlier versions stored it: no `special` key.
        let json = #"{"enabled":["add"],"addLeft":{"min":2,"max":100},"addRight":{"min":2,"max":100},"mulLeft":{"min":2,"max":12},"mulRight":{"min":2,"max":100},"duration":60}"#
        let settings = try JSONDecoder().decode(GameSettings.self, from: Data(json.utf8))
        #expect(settings.special == nil)
        #expect(Drill.title(for: settings) == "Addition")
    }
}

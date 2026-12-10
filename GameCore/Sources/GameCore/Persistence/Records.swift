import Foundation
import SwiftData

@Model
final class RoundRecord {
    @Attribute(.unique) var id: UUID
    var date: Date
    var score: Int
    var fastestAnswer: Double?
    var level: Int?
    /// Optional, so stores written without it still open.
    var finishTime: Double?
    /// `GameSettings` as JSON.
    var settings: Data

    init(_ result: RoundResult) throws {
        id = result.id
        date = result.date
        score = result.score
        fastestAnswer = result.fastestAnswer
        level = result.level
        finishTime = result.finishTime
        settings = try JSONEncoder().encode(result.settings)
    }

    func result() throws -> RoundResult {
        RoundResult(
            id: id, date: date, settings: try JSONDecoder().decode(GameSettings.self, from: settings),
            score: score, fastestAnswer: fastestAnswer, level: level, finishTime: finishTime)
    }
}

@Model
final class SettingsRecord {
    var settings: Data

    init(settings: Data) {
        self.settings = settings
    }
}

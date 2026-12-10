import Foundation

/// The training report card, computed from the rounds played.
public struct Transcript: Equatable, Sendable {
    /// Best grade per drill title. A drill never played has none.
    public let grades: [String: Grade]
    /// What to practice next.
    public let assigned: Drill
    /// Correct answers in training rounds today.
    public let solvedToday: Int

    public init(history: [RoundResult], now: Date, calendar: Calendar) {
        var paces: [String: Double] = [:]
        var solved = 0
        for result in history where result.level == nil {
            if calendar.isDate(result.date, inSameDayAs: now) { solved += result.score }
            if let drill = Drill.matching(result.settings) {
                paces[drill.title] = max(paces[drill.title] ?? 0, result.problemsPerMinute)
            }
        }
        var grades: [String: Grade] = [:]
        for drill in Drill.all {
            if let pace = paces[drill.title] { grades[drill.title] = Grade(pace: pace, par: drill.parPace) }
        }
        self.grades = grades
        solvedToday = solved
        assigned = Self.assignment(paces: paces)
    }

    public func grade(for drill: Drill) -> Grade? {
        grades[drill.title]
    }

    /// The weakest drill while it is below a B, then something never tried, then the weakest.
    /// A newcomer starts with the first drill.
    private static func assignment(paces: [String: Double]) -> Drill {
        let weakest = Drill.all
            .compactMap { drill in paces[drill.title].map { (drill: drill, share: $0 / drill.parPace) } }
            .min { $0.share < $1.share }
        guard let weakest else { return Drill.all[0] }
        if Grade(pace: weakest.share, par: 1) < .b { return weakest.drill }
        return Drill.all.first { paces[$0.title] == nil } ?? weakest.drill
    }
}

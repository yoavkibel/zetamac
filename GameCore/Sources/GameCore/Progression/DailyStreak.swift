import Foundation

public enum DailyStreak {
    /// Consecutive calendar days with a round, ending today or yesterday.
    /// Yesterday still counts because today is not over yet.
    public static func length(dates: [Date], now: Date, calendar: Calendar) -> Int {
        let played = Set(dates.map { calendar.startOfDay(for: $0) })
        func previous(_ day: Date) -> Date {
            calendar.startOfDay(for: calendar.date(byAdding: .day, value: -1, to: day)!)
        }

        var day = calendar.startOfDay(for: now)
        if !played.contains(day) { day = previous(day) }

        var length = 0
        while played.contains(day) {
            length += 1
            day = previous(day)
        }
        return length
    }
}

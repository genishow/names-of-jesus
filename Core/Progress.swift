import Foundation

/// The days on which at least one name was finished. Only the count is ever shown.
struct PrayerDays: Equatable, Codable {
    private(set) var days: Set<String> = []
    var count: Int { days.count }

    static func key(_ date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
    /// Returns true when this is the first name finished on that day.
    @discardableResult
    mutating func record(_ date: Date, calendar: Calendar = .current) -> Bool {
        days.insert(Self.key(date, calendar: calendar)).inserted
    }
}

/// The place in the prayer, saved after every name.
struct SavedPlace: Equatable, Codable {
    var scope: QueueScope
    var currentID: Int
}

/// What one prayer added up to, for the end card.
struct SessionSummary: Equatable {
    var names = 0
    var seconds = 0.0
    var minutes: Int { max(1, Int((seconds / 60).rounded())) }
}

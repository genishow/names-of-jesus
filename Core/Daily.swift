import Foundation

/// The Name of the day: the same name for everyone on the same day.
enum DailyName {
    /// The verified names that have sound, in the fixed daily order.
    static func pool(_ catalog: NameCatalog, library: ClipLibrary) -> [NameEntry] {
        let verified = catalog.entries.filter { $0.verified && !$0.isSign }
        var withSound = verified.filter { library.has(Clip.original($0.id)) }
        if withSound.isEmpty {
            // A launch with meaning clips only: names that can be heard in some language.
            withSound = verified.filter { e in AppLanguage.allCases.contains { library.has(Clip.meaning(e.id, $0)) } }
        }
        if withSound.isEmpty { withSound = verified }
        return withSound.sorted {
            let a = ($0.id * AppConfig.dailyMultiplier) % AppConfig.dailyModulus
            let b = ($1.id * AppConfig.dailyMultiplier) % AppConfig.dailyModulus
            return a != b ? a < b : $0.id < $1.id
        }
    }

    static func daysSinceEpoch(_ date: Date, calendar: Calendar = .current) -> Int {
        var c = DateComponents()
        c.year = AppConfig.dailyEpoch.year; c.month = AppConfig.dailyEpoch.month; c.day = AppConfig.dailyEpoch.day
        guard let epoch = calendar.date(from: c) else { return 0 }
        let from = calendar.startOfDay(for: epoch), to = calendar.startOfDay(for: date)
        return calendar.dateComponents([.day], from: from, to: to).day ?? 0
    }

    static func name(on date: Date, catalog: NameCatalog, library: ClipLibrary, calendar: Calendar = .current) -> NameEntry? {
        let names = pool(catalog, library: library)
        guard !names.isEmpty else { return nil }
        let days = daysSinceEpoch(date, calendar: calendar)
        let i = ((days % names.count) + names.count) % names.count
        return names[i]
    }
}

import Foundation
import UserNotifications

/// The daily reminder with the Name of the day. Each day has a different name,
/// so the next 30 days are scheduled one by one each time the app opens.
@MainActor
enum DailyReminder {
    private static let prefix = "daily-"

    /// Asks for permission. Only called when the person turns the reminder on.
    static func askPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    static func cancelAll() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            center.removePendingNotificationRequests(withIdentifiers: requests.map(\.identifier).filter { $0.hasPrefix(prefix) })
        }
    }

    static func reschedule(settings: AppSettings, catalog: NameCatalog, library: ClipLibrary) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard settings.reminderOn else { return }
        let status = await center.notificationSettings().authorizationStatus
        guard status == .authorized || status == .provisional else { return }

        let calendar = Calendar.current
        let now = Date()
        for offset in 0..<AppConfig.reminderDaysAhead {
            guard let day = calendar.date(byAdding: .day, value: offset, to: now) else { continue }
            var parts = calendar.dateComponents([.year, .month, .day], from: day)
            parts.hour = settings.reminderHour
            parts.minute = settings.reminderMinute
            guard let fire = calendar.date(from: parts), fire > now,
                  let name = DailyName.name(on: day, catalog: catalog, library: library, calendar: calendar) else { continue }
            let content = UNMutableNotificationContent()
            content.title = settings.t("notify_title")
            content.body = settings.t("notify_body", ["name": name.latinLetters, "meaning": name.short(settings.language)])
            content.sound = .default
            let request = UNNotificationRequest(identifier: prefix + PrayerDays.key(day, calendar: calendar), content: content,
                                                trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
            try? await center.add(request)
        }
    }
}

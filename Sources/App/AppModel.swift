import SwiftUI

/// Everything the screens share: the names, the sound, the settings and the purchase.
@MainActor
final class AppModel: ObservableObject {
    let catalog: NameCatalog
    let audio: AudioFolder
    let settings: AppSettings
    let player: PrayerPlayer
    let store: PurchaseStore
    let musicTracks: [MusicTrack]

    @Published var playerOpen = false
    @Published var unlockOpen = false
    /// The name whose page is open.
    @Published var openName: NameEntry?
    @Published var tab: Tab = .pray
    /// Set by the Pray tab's "Signs of his name" card: the Names tab opens on this category.
    @Published var namesCategory: Int?

    enum Tab { case pray, names, more }

    init() {
        let text = Bundle.main.url(forResource: AppConfig.dataFileName, withExtension: "csv")
            .flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
        catalog = (try? NameCatalog(csv: text)) ?? NameCatalog(entries: [])
        audio = AudioFolder.bundled()
        musicTracks = audio.musicTracks()

        let defaults: UserDefaults
        if Launch.isUITest || Launch.isUnitTest || Launch.demo {
            let name = "ui-test"
            defaults = UserDefaults(suiteName: name) ?? .standard
            defaults.removePersistentDomain(forName: name)
            if !Launch.fresh { defaults.set(true, forKey: "onboarded") }
            if Launch.dawn { defaults.set(Appearance.dawn.rawValue, forKey: "appearance") }
            if Launch.amharic { defaults.set(AppLanguage.am.rawValue, forKey: "language") }
        } else {
            defaults = .standard
        }
        settings = AppSettings(store: defaults, hasAppMusic: !musicTracks.isEmpty)
        if settings.musicChoice == .app && musicTracks.isEmpty { settings.musicChoice = .none }
        store = PurchaseStore()
        player = PrayerPlayer(catalog: catalog, audio: audio, settings: settings)
        player.isFull = { [weak store] in store?.isFull ?? false }
    }

    var access: Access { store.access }
    var lang: AppLanguage { settings.language }

    /// The names a person may see in lists, search and favorites.
    var visibleNames: [NameEntry] { QueueBuilder.visible(catalog, verifiedOnly: settings.verifiedOnly) }

    var nameOfDay: NameEntry? { DailyName.name(on: Date(), catalog: catalog, library: audio.library) }

    /// Starts a prayer and opens the player. A locked category opens the full version page instead.
    func play(_ scope: QueueScope, startAt id: Int? = nil) {
        if case .category(let order) = scope, !access.categoryOpen(order) { unlockOpen = true; return }
        if player.play(scope, startAt: id) { playerOpen = true }
    }

    func continueOrPlayAll() {
        if player.isActive { playerOpen = true; if !player.isPlaying { player.resume() }; return }
        if player.continuePrayer() { playerOpen = true }
    }

    func rescheduleReminder() {
        Task { await DailyReminder.reschedule(settings: settings, catalog: catalog, library: audio.library) }
    }
}

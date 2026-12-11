import Foundation
import SwiftUI

/// Everything saved on the phone. Nothing here leaves the device.
@MainActor
final class AppSettings: ObservableObject {
    private let store: UserDefaults

    @Published var language: AppLanguage { didSet { store.set(language.rawValue, forKey: "language") } }
    @Published var onboarded: Bool { didSet { store.set(onboarded, forKey: "onboarded") } }
    @Published var hear: HearMode { didSet { store.set(hear.rawValue, forKey: "hear") } }
    /// 0 is "Listen only".
    @Published var repeatCount: Int { didSet { store.set(repeatCount, forKey: "repeatCount") } }
    @Published var countMode: CountMode { didSet { store.set(countMode.rawValue, forKey: "countMode") } }
    @Published var pace: Pace { didSet { store.set(pace.rawValue, forKey: "pace") } }
    @Published var bell: Bool { didSet { store.set(bell, forKey: "bell") } }
    @Published var musicChoice: MusicChoice { didSet { store.set(musicChoice.rawValue, forKey: "musicChoice") } }
    @Published var musicTrackID: String { didSet { store.set(musicTrackID, forKey: "musicTrackID") } }
    @Published var musicVolume: Double { didSet { store.set(musicVolume, forKey: "musicVolume") } }
    /// The name of the person's own music file inside the app's storage. Empty when none.
    @Published var ownMusicFile: String { didSet { store.set(ownMusicFile, forKey: "ownMusicFile") } }
    @Published var timer: PrayerTimer { didSet { save(timer, "timer") } }
    @Published var verifiedOnly: Bool { didSet { store.set(verifiedOnly, forKey: "verifiedOnly") } }
    @Published var reminderOn: Bool { didSet { store.set(reminderOn, forKey: "reminderOn") } }
    @Published var reminderHour: Int { didSet { store.set(reminderHour, forKey: "reminderHour") } }
    @Published var reminderMinute: Int { didSet { store.set(reminderMinute, forKey: "reminderMinute") } }
    @Published var appearance: Appearance { didSet { store.set(appearance.rawValue, forKey: "appearance") } }
    @Published var favorites: Set<Int> { didSet { store.set(Array(favorites).sorted(), forKey: "favorites") } }
    @Published var prayerDays: PrayerDays { didSet { save(prayerDays, "prayerDays") } }
    @Published var savedPlace: SavedPlace? { didSet { save(savedPlace, "savedPlace") } }
    @Published var ratingAsked: Bool { didSet { store.set(ratingAsked, forKey: "ratingAsked") } }

    init(store: UserDefaults = .standard, hasAppMusic: Bool = false) {
        self.store = store
        func raw<T: RawRepresentable>(_ key: String, _ fallback: T) -> T where T.RawValue == String {
            store.string(forKey: key).flatMap(T.init(rawValue:)) ?? fallback
        }
        func load<T: Decodable>(_ key: String, _ type: T.Type) -> T? {
            store.data(forKey: key).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
        }
        language = raw("language", AppLanguage.en)
        onboarded = store.bool(forKey: "onboarded")
        hear = raw("hear", HearMode.both)
        repeatCount = store.object(forKey: "repeatCount") as? Int ?? AppConfig.firstRepeatCount
        countMode = raw("countMode", CountMode.timed)
        pace = raw("pace", Pace.normal)
        bell = store.object(forKey: "bell") as? Bool ?? true
        // With the owner's tracks in the app a new user starts with App music; without them, Silence.
        musicChoice = raw("musicChoice", hasAppMusic ? MusicChoice.app : MusicChoice.none)
        musicTrackID = store.string(forKey: "musicTrackID") ?? ""
        musicVolume = store.object(forKey: "musicVolume") as? Double ?? AppConfig.musicStartVolume
        ownMusicFile = store.string(forKey: "ownMusicFile") ?? ""
        timer = load("timer", PrayerTimer.self) ?? .off
        verifiedOnly = store.bool(forKey: "verifiedOnly")
        reminderOn = store.bool(forKey: "reminderOn")
        reminderHour = store.object(forKey: "reminderHour") as? Int ?? AppConfig.reminderHour
        reminderMinute = store.object(forKey: "reminderMinute") as? Int ?? AppConfig.reminderMinute
        appearance = raw("appearance", Appearance.night)
        favorites = Set(store.array(forKey: "favorites") as? [Int] ?? [])
        prayerDays = load("prayerDays", PrayerDays.self) ?? PrayerDays()
        savedPlace = load("savedPlace", SavedPlace.self)
        ratingAsked = store.bool(forKey: "ratingAsked")
    }

    private func save<T: Encodable>(_ value: T?, _ key: String) {
        if let value, let data = try? JSONEncoder().encode(value) { store.set(data, forKey: key) }
        else { store.removeObject(forKey: key) }
    }

    /// A screen word in the chosen language.
    func t(_ key: String, _ values: [String: String] = [:]) -> String { Words.text(key, language, values) }

    func toggleFavorite(_ id: Int) {
        if favorites.contains(id) { favorites.remove(id) } else { favorites.insert(id) }
    }

    var repeatLabel: String {
        repeatCount == 0 ? t("listen_only") : t("times", ["n": String(repeatCount)])
    }

    func timerLabel(_ timer: PrayerTimer) -> String {
        switch timer {
        case .off: t("timer_off")
        case .minutes(let n): t("timer_minutes", ["n": String(n)])
        case .endOfCategory: t("timer_category")
        }
    }

    var colorScheme: ColorScheme? {
        switch appearance {
        case .auto: nil
        case .night: .dark
        case .dawn: .light
        }
    }
}

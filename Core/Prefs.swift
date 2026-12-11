import Foundation

enum HearMode: String, CaseIterable, Codable {
    case both, original, mine
    var key: String { switch self { case .both: "hear_both"; case .original: "hear_original"; case .mine: "hear_mine" } }
}

enum CountMode: String, CaseIterable, Codable {
    case timed, tap
    var key: String { self == .timed ? "count_timed" : "count_tap" }
}

enum Pace: String, CaseIterable, Codable {
    case slow, normal, fast
    var factor: Double {
        switch self {
        case .slow: AppConfig.paceSlow
        case .normal: AppConfig.paceNormal
        case .fast: AppConfig.paceFast
        }
    }
    var key: String { "pace_\(rawValue)" }
}

enum MusicChoice: String, CaseIterable, Codable {
    case app, mine, none
    var key: String { "music_\(rawValue)" }
}

enum Appearance: String, CaseIterable, Codable {
    case auto, night, dawn
    var key: String { "theme_\(rawValue)" }
}

/// When the prayer should end by itself.
enum PrayerTimer: Equatable, Codable {
    case off
    case minutes(Int)
    case endOfCategory
}

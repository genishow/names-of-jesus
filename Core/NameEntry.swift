import Foundation

enum AppLanguage: String, CaseIterable, Codable {
    case en, am
}

/// One row of the data file.
struct NameEntry: Identifiable, Equatable {
    let id: Int
    let tier: String
    let part: String
    let partTitle: String
    let original: String
    let language: String
    let script: String
    let isRTL: Bool
    let latinLetters: String
    let sayIt: String
    let english: String
    let amharic: String
    let shortEn: String
    let shortAm: String
    let speakMeaning: Bool
    let meaningKnown: Bool
    let source: String
    let kind: String
    let theme: String
    let themeAm: String
    let themeOrder: Int
    let playOrder: Int
    let historyEn: String
    let historyAm: String
    let verified: Bool
    let voice: String
    /// Extra columns for later languages, such as `short_xx` and `history_xx`.
    let extra: [String: String]

    /// A sign is shown and never spoken.
    var isSign: Bool { voice == "none" }

    func short(_ lang: AppLanguage) -> String { localized("short", lang) ?? (lang == .am ? shortAm : shortEn) }
    func full(_ lang: AppLanguage) -> String { lang == .am ? amharic : english }
    func history(_ lang: AppLanguage) -> String { localized("history", lang) ?? (lang == .am ? historyAm : historyEn) }
    func themeName(_ lang: AppLanguage) -> String { lang == .am ? themeAm : theme }

    private func localized(_ column: String, _ lang: AppLanguage) -> String? {
        extra["\(column)_\(lang.rawValue)"]
    }

    /// True when the short line says nothing new after the name, so it is not spoken.
    func shortLineRepeatsName(_ lang: AppLanguage) -> Bool {
        Fold.plain(short(lang)) == Fold.plain(original)
    }
}

struct NameCategory: Identifiable, Equatable {
    let order: Int
    let title: String
    let titleAm: String
    let count: Int
    let verifiedCount: Int
    /// A category with nothing to speak, such as "Signs of his name".
    let isSilent: Bool
    var id: Int { order }
    func name(_ lang: AppLanguage) -> String { lang == .am ? titleAm : title }
}

enum Fold {
    /// Lower case, for comparing two texts.
    static func plain(_ s: String) -> String {
        s.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
    /// Lower case with accent marks and vowel points removed, for search.
    static func search(_ s: String) -> String {
        let decomposed = s.decomposedStringWithCanonicalMapping.lowercased()
        var out = String.UnicodeScalarView()
        for u in decomposed.unicodeScalars where !u.properties.generalCategory.isMark { out.append(u) }
        return String(out)
    }
}

private extension Unicode.GeneralCategory {
    var isMark: Bool { self == .nonspacingMark || self == .spacingMark || self == .enclosingMark }
}

enum CatalogError: Error { case missingColumn(String), badRow(Int), empty }

/// All the names, loaded once and kept in memory.
struct NameCatalog {
    let entries: [NameEntry]          // sorted by play order
    let categories: [NameCategory]    // sorted by theme order
    private let byID: [Int: NameEntry]

    static let columns = ["id", "tier", "part", "part_title", "original", "language", "script", "direction",
                          "latin_letters", "say_it", "english", "amharic", "short_en", "short_am", "speak_meaning",
                          "meaning_known", "source", "kind", "theme", "theme_am", "theme_order", "play_order",
                          "history_en", "history_am", "verified", "voice"]

    init(csv text: String) throws {
        let rows = CSV.parse(text)
        guard let header = rows.first, rows.count > 1 else { throw CatalogError.empty }
        var index: [String: Int] = [:]
        for (i, name) in header.enumerated() { index[name] = i }
        for c in Self.columns where index[c] == nil { throw CatalogError.missingColumn(c) }
        let known = Set(Self.columns)
        var list: [NameEntry] = []
        list.reserveCapacity(rows.count - 1)
        for (n, row) in rows.dropFirst().enumerated() {
            guard row.count == header.count else { throw CatalogError.badRow(n + 2) }
            func v(_ c: String) -> String { row[index[c]!] }
            guard let id = Int(v("id")), let themeOrder = Int(v("theme_order")), let playOrder = Int(v("play_order"))
            else { throw CatalogError.badRow(n + 2) }
            var extra: [String: String] = [:]
            for (name, i) in index where !known.contains(name) { extra[name] = row[i] }
            list.append(NameEntry(
                id: id, tier: v("tier"), part: v("part"), partTitle: v("part_title"), original: v("original"),
                language: v("language"), script: v("script"), isRTL: v("direction") == "rtl",
                latinLetters: v("latin_letters"), sayIt: v("say_it"), english: v("english"), amharic: v("amharic"),
                shortEn: v("short_en"), shortAm: v("short_am"), speakMeaning: v("speak_meaning") == "yes",
                meaningKnown: v("meaning_known") == "yes", source: v("source"), kind: v("kind"), theme: v("theme"),
                themeAm: v("theme_am"), themeOrder: themeOrder, playOrder: playOrder, historyEn: v("history_en"),
                historyAm: v("history_am"), verified: v("verified") == "yes", voice: v("voice"), extra: extra))
        }
        self.init(entries: list)
    }

    init(entries list: [NameEntry]) {
        entries = list.sorted { $0.playOrder < $1.playOrder }
        byID = Dictionary(list.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        var cats: [Int: (String, String, Int, Int, Bool)] = [:]
        for e in list {
            let c = cats[e.themeOrder] ?? (e.theme, e.themeAm, 0, 0, true)
            cats[e.themeOrder] = (c.0, c.1, c.2 + 1, c.3 + (e.verified ? 1 : 0), c.4 && e.isSign)
        }
        categories = cats.map { NameCategory(order: $0.key, title: $0.value.0, titleAm: $0.value.1, count: $0.value.2,
                                             verifiedCount: $0.value.3, isSilent: $0.value.4) }
            .sorted { $0.order < $1.order }
    }

    func entry(_ id: Int) -> NameEntry? { byID[id] }
    func category(_ order: Int) -> NameCategory? { categories.first { $0.order == order } }
    func entries(inCategory order: Int) -> [NameEntry] { entries.filter { $0.themeOrder == order } }

    /// The distinct languages of the names, for the filter.
    var languages: [String] { Array(Set(entries.map(\.language))).sorted() }
}

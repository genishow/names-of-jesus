import Foundation

struct NameFilter: Equatable {
    var text = ""
    /// nil shows both; true shows verified sources only; false shows old book sources only.
    var verified: Bool? = nil
    var category: Int? = nil
    var language: String? = nil

    var isEmpty: Bool { self == NameFilter() }
}

enum NameSearch {
    static func matches(_ e: NameEntry, _ f: NameFilter) -> Bool {
        if let v = f.verified, e.verified != v { return false }
        if let c = f.category, e.themeOrder != c { return false }
        if let l = f.language, e.language != l { return false }
        let needle = Fold.search(f.text.trimmingCharacters(in: .whitespacesAndNewlines))
        if needle.isEmpty { return true }
        for field in [e.original, e.latinLetters, e.english, e.amharic, e.shortEn, e.shortAm]
        where Fold.search(field).contains(needle) { return true }
        return false
    }

    static func filter(_ rows: [NameEntry], _ f: NameFilter) -> [NameEntry] {
        f.isEmpty ? rows : rows.filter { matches($0, f) }
    }
}

import Foundation

/// What a queue is made from.
enum QueueScope: Equatable, Codable {
    case all
    case category(Int)
    case favorites
    case single(Int)
}

struct QueueOptions: Equatable {
    var verifiedOnly = false
    var hear: HearMode = .both
    var language: AppLanguage = .en
    var isFull = true
}

/// One name in a queue, with the clips it plays.
struct QueueItem: Equatable, Identifiable {
    let entry: NameEntry
    /// The first clip: the name in its original language, or the short line in "My language only".
    let leadClip: String
    /// The short line spoken after the repeat time, when there is one.
    let meaningClip: String?
    /// True when the short line stands in the place of the name ("My language only").
    let meaningLeads: Bool
    /// True when the category title comes before this name.
    let startsCategory: Bool
    var id: Int { entry.id }
}

enum QueueBuilder {
    /// The clips one name needs in this mode. `nil` when the name is never spoken.
    static func clips(for e: NameEntry, _ o: QueueOptions) -> (lead: String, meaning: String?, meaningLeads: Bool)? {
        if e.isSign { return nil }
        let meaning = Clip.meaning(e.id, o.language)
        switch o.hear {
        case .original:
            return (Clip.original(e.id), nil, false)
        case .both:
            let spoken = e.speakMeaning && !e.shortLineRepeatsName(o.language)
            return (Clip.original(e.id), spoken ? meaning : nil, false)
        case .mine:
            if e.meaningKnown && e.speakMeaning { return (meaning, nil, true) }
            return (Clip.original(e.id), e.speakMeaning ? meaning : nil, false)
        }
    }

    /// True when every clip this name needs is in the app.
    static func hasSound(_ e: NameEntry, _ o: QueueOptions, _ library: ClipLibrary) -> Bool {
        guard let c = clips(for: e, o) else { return false }
        return library.has(c.lead) && (c.meaning.map(library.has) ?? true)
    }

    /// The rows a person may see in lists, search and favorites.
    static func visible(_ catalog: NameCatalog, verifiedOnly: Bool) -> [NameEntry] {
        verifiedOnly ? catalog.entries.filter(\.verified) : catalog.entries
    }

    static func build(_ catalog: NameCatalog, scope: QueueScope, options o: QueueOptions,
                      library: ClipLibrary, favorites: Set<Int> = []) -> [QueueItem] {
        var rows = visible(catalog, verifiedOnly: o.verifiedOnly)
        switch scope {
        case .all:
            if !o.isFull { rows = rows.filter { AppConfig.freeCategories.contains($0.themeOrder) } }
        case .category(let order):
            rows = rows.filter { $0.themeOrder == order }
        case .favorites:
            rows = rows.filter { favorites.contains($0.id) }
            if !o.isFull { rows = rows.filter { AppConfig.freeCategories.contains($0.themeOrder) } }
        case .single(let id):
            rows = catalog.entry(id).map { [$0] } ?? []
        }

        var items: [QueueItem] = []
        var seenOriginals = Set<String>()
        var spokenLines: [Int: Set<String>] = [:]
        var lastCategory: Int? = nil
        let titles: Bool = { if case .single = scope { return false } else { return true } }()

        for e in rows {
            guard let c = clips(for: e, o), library.has(c.lead), c.meaning.map(library.has) ?? true else { continue }
            let word = Fold.plain(e.original)
            if seenOriginals.contains(word) { continue }
            if c.meaningLeads {
                let line = Fold.plain(e.short(o.language))
                if spokenLines[e.themeOrder, default: []].contains(line) { continue }
                spokenLines[e.themeOrder, default: []].insert(line)
            }
            seenOriginals.insert(word)
            items.append(QueueItem(entry: e, leadClip: c.lead, meaningClip: c.meaning, meaningLeads: c.meaningLeads,
                                   startsCategory: titles && e.themeOrder != lastCategory))
            lastCategory = e.themeOrder
        }
        return items
    }
}

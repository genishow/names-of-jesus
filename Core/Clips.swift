import Foundation

/// Where each sound file lives, relative to the `audio` folder.
enum Clip {
    static let ext = "m4a"
    static func original(_ id: Int) -> String { "original/\(id).\(ext)" }
    static func meaning(_ id: Int, _ lang: AppLanguage) -> String { "meaning_\(lang.rawValue)/\(id).\(ext)" }
    static func category(_ order: Int, _ lang: AppLanguage) -> String { "category_\(lang.rawValue)/\(order).\(ext)" }
    static func amen(_ lang: AppLanguage) -> String { "common/amen_\(lang.rawValue).\(ext)" }
}

/// The sound files that exist. Read from the folders one time at launch.
struct ClipLibrary: Equatable {
    let paths: Set<String>
    init(paths: Set<String>) { self.paths = paths }
    func has(_ path: String) -> Bool { paths.contains(path) }

    /// Reads the `audio` folder: every file one level down, such as `original/12.m4a`.
    init(folder: URL, fileManager: FileManager = .default) {
        var found = Set<String>()
        let subfolders = (try? fileManager.contentsOfDirectory(atPath: folder.path)) ?? []
        for sub in subfolders {
            let files = (try? fileManager.contentsOfDirectory(atPath: folder.appendingPathComponent(sub).path)) ?? []
            for f in files where f.hasSuffix("." + Clip.ext) { found.insert("\(sub)/\(f)") }
        }
        paths = found
    }

    /// Every clip the data asks for. Used by tests and by the audio tool's counts.
    static func complete(for catalog: NameCatalog) -> ClipLibrary {
        var all = Set<String>()
        for e in catalog.entries where !e.isSign {
            all.insert(Clip.original(e.id))
            if e.speakMeaning { for l in AppLanguage.allCases { all.insert(Clip.meaning(e.id, l)) } }
        }
        for c in catalog.categories where !c.isSilent {
            for l in AppLanguage.allCases { all.insert(Clip.category(c.order, l)) }
        }
        for l in AppLanguage.allCases { all.insert(Clip.amen(l)) }
        return ClipLibrary(paths: all)
    }
}

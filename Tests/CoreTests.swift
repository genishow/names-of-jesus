import XCTest
#if canImport(NamesCore)
@testable import NamesCore
#else
@testable import NamesOfJesus
#endif

/// The real data file, read from the source tree.
enum TestData {
    static let catalog: NameCatalog = {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/names-of-jesus-v10.csv")
        let text = try! String(contentsOf: url, encoding: .utf8)
        return try! NameCatalog(csv: text)
    }()
    static let allClips = ClipLibrary.complete(for: catalog)
    static func queue(_ scope: QueueScope = .all, verifiedOnly: Bool = false, hear: HearMode = .both,
                      language: AppLanguage = .en, isFull: Bool = true, library: ClipLibrary? = nil,
                      favorites: Set<Int> = []) -> [QueueItem] {
        QueueBuilder.build(catalog, scope: scope,
                           options: QueueOptions(verifiedOnly: verifiedOnly, hear: hear, language: language, isFull: isFull),
                           library: library ?? allClips, favorites: favorites)
    }
}

final class CSVTests: XCTestCase {
    func testQuotesCommasAndLineBreaks() {
        let rows = CSV.parse("\u{FEFF}a,b,c\r\n1,\"x, \"\"y\"\"\",3\n4,\"two\nlines\",\n")
        XCTAssertEqual(rows, [["a", "b", "c"], ["1", "x, \"y\"", "3"], ["4", "two\nlines", ""]])
    }
}

final class DataTests: XCTestCase {
    let c = TestData.catalog

    // Test 1 of section 20.
    func testAllRowsLoadWithTheRightCounts() {
        XCTAssertEqual(c.entries.count, 632)
        XCTAssertEqual(Set(c.entries.map(\.id)), Set(1...632))
        XCTAssertEqual(c.entries.map(\.playOrder), Array(1...632))
        let tiers = Dictionary(grouping: c.entries, by: \.tier).mapValues(\.count)
        XCTAssertEqual(tiers, ["confirmed": 188, "early-church": 105, "church-prayer": 42, "claimed": 297])
        XCTAssertEqual(c.entries.filter(\.verified).count, 335)
        XCTAssertFalse(c.entries.contains { $0.tier == "claimed" && $0.verified })
        XCTAssertEqual(c.entries.filter(\.isRTL).count, 49)
        XCTAssertEqual(c.entries.filter(\.isSign).count, 17)
        XCTAssertEqual(c.entries.filter { !$0.meaningKnown }.count, 167)
    }

    func testNoCellIsEmpty() {
        for e in c.entries {
            for v in [e.original, e.language, e.script, e.latinLetters, e.sayIt, e.english, e.amharic, e.shortEn,
                      e.shortAm, e.source, e.theme, e.themeAm, e.historyEn, e.historyAm, e.voice] {
                XCTAssertFalse(v.isEmpty, "id \(e.id)")
            }
        }
    }

    func testCategoriesComeFromTheData() {
        XCTAssertEqual(c.categories.map(\.order), Array(1...15))
        XCTAssertEqual(c.categories.map(\.count), [27, 100, 21, 34, 40, 22, 10, 8, 30, 19, 46, 24, 15, 17, 219])
        XCTAssertEqual(c.categories.map(\.verifiedCount), [23, 74, 16, 33, 34, 17, 10, 7, 24, 11, 42, 22, 13, 9, 0])
        XCTAssertEqual(c.category(1)?.title, "His own name")
        XCTAssertEqual(c.category(3)?.titleAm, "መድኃኒት")
        XCTAssertEqual(c.categories.filter(\.isSilent).map(\.order), [14])
    }

    // Test 3: the right-to-left names.
    func testRightToLeftNames() {
        XCTAssertEqual(c.entry(1)?.script, "Hebrew"); XCTAssertEqual(c.entry(1)?.isRTL, true)
        XCTAssertEqual(c.entry(5)?.script, "Syriac"); XCTAssertEqual(c.entry(5)?.isRTL, true)
        XCTAssertEqual(c.entry(8)?.script, "Arabic"); XCTAssertEqual(c.entry(8)?.isRTL, true)
        XCTAssertEqual(c.entry(62)?.isRTL, false)
    }

    // Test 15: which badge each name gets.
    func testBadgeData() {
        for id in [1, 62, 186, 511] { XCTAssertEqual(c.entry(id)?.verified, true, "id \(id)") }
        for id in [300, 600] { XCTAssertEqual(c.entry(id)?.verified, false, "id \(id)") }
    }

    func testClipCounts() {
        // Section 9: 615 names, 615 short lines in each language, 14 titles in each, and Amen in each.
        XCTAssertEqual(TestData.allClips.paths.count, 1875)
        let verifiedOnly = ClipLibrary.complete(for: NameCatalog(entries: c.entries.filter(\.verified)))
        XCTAssertEqual(verifiedOnly.paths.count, 1006)
    }

    func testLaterLanguagesComeAsExtraColumns() throws {
        let csv = NameCatalog.columns.joined(separator: ",") + ",short_fr\n"
            + "1,confirmed,1,p,X,Greek,Greek,ltr,x,x,e,a,se,sa,yes,yes,s,title,t,ta,1,1,he,ha,yes,Greek,court\n"
        let cat = try NameCatalog(csv: csv)
        XCTAssertEqual(cat.entry(1)?.extra["short_fr"], "court")
    }
}

final class QueueTests: XCTestCase {
    let c = TestData.catalog

    // Test 4.
    func testPlayAllSizes() {
        let all = TestData.queue()
        XCTAssertEqual(all.count, 601)
        XCTAssertEqual(all.map(\.entry.playOrder), all.map(\.entry.playOrder).sorted())
        XCTAssertEqual(TestData.queue(verifiedOnly: true).count, 326)
        // One title at each change of category: 14 spoken categories.
        XCTAssertEqual(all.filter(\.startsCategory).count, 14)
        XCTAssertEqual(all.filter(\.startsCategory).map(\.entry.themeOrder), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 15])
    }

    // Test 5.
    func testVerifiedOnlyLeavesOutOldBookNames() {
        XCTAssertTrue(TestData.queue(verifiedOnly: true).allSatisfy(\.entry.verified))
        XCTAssertTrue(QueueBuilder.visible(c, verifiedOnly: true).allSatisfy(\.verified))
        XCTAssertEqual(QueueBuilder.visible(c, verifiedOnly: true).count, 335)
        XCTAssertTrue(TestData.queue(.favorites, verifiedOnly: true, favorites: [1, 300, 600]).map(\.id) == [1])
    }

    // Test 6.
    func testSameWordTwiceIsPlayedOnce() {
        let strength = TestData.queue().filter { $0.entry.themeOrder == 5 }
        for word in ["leo", "petra"] {
            let inData = c.entries(inCategory: 5).filter { Fold.plain($0.original) == word }
            XCTAssertEqual(inData.count, 2, word)
            let played = strength.filter { Fold.plain($0.entry.original) == word }
            XCTAssertEqual(played.map(\.id), [inData[0].id], word)
        }
    }

    // Test 7.
    func testSignsNeverPlay() {
        let all = Set(TestData.queue().map(\.id))
        XCTAssertFalse(all.contains(283)); XCTAssertFalse(all.contains(568))
        XCTAssertNotNil(c.entry(283)); XCTAssertNotNil(c.entry(568))
        XCTAssertTrue(TestData.queue(.category(14)).isEmpty)
        XCTAssertTrue(TestData.queue(.single(283)).isEmpty)
    }

    // Test 9.
    func testUnknownMeaningIsSpokenWithItsBook() {
        let item = TestData.queue(.single(600))[0]
        XCTAssertEqual(item.leadClip, Clip.original(600))
        XCTAssertEqual(item.meaningClip, Clip.meaning(600, .en))
        XCTAssertEqual(item.entry.shortEn, "Meaning unknown. From the Prayer of Peter.")
        XCTAssertFalse(item.startsCategory)
        // The same in "My language only": the name clip plays as usual and the line follows.
        let mine = TestData.queue(.single(600), hear: .mine, language: .am)[0]
        XCTAssertEqual(mine.leadClip, Clip.original(600))
        XCTAssertEqual(mine.meaningClip, Clip.meaning(600, .am))
        XCTAssertFalse(mine.meaningLeads)
    }

    // Test 10.
    func testMyLanguageOnly() {
        XCTAssertEqual(TestData.queue(hear: .mine, language: .en).count, 522)
        XCTAssertEqual(TestData.queue(hear: .mine, language: .am).count, 516)
        let item = TestData.queue(.single(62), hear: .mine, language: .am)[0]
        XCTAssertEqual(item.leadClip, Clip.meaning(62, .am))
        XCTAssertNil(item.meaningClip)
        XCTAssertTrue(item.meaningLeads)
        // Works with the audio/original folder empty.
        let noOriginals = ClipLibrary(paths: TestData.allClips.paths.filter { !$0.hasPrefix("original/") })
        let q = TestData.queue(verifiedOnly: true, hear: .mine, language: .am, library: noOriginals)
        XCTAssertEqual(q.count, 256)
        XCTAssertTrue(q.allSatisfy(\.meaningLeads))
    }

    func testOriginalOnlySkipsTheMeaning() {
        let q = TestData.queue(hear: .original)
        XCTAssertEqual(q.count, 601)
        XCTAssertTrue(q.allSatisfy { $0.meaningClip == nil })
    }

    func testMeaningIsSkippedWhenItIsTheNameItself() {
        let same = c.entries.first { !$0.isSign && $0.shortLineRepeatsName(.en) }!
        XCTAssertNil(TestData.queue(.single(same.id), language: .en)[0].meaningClip)
        XCTAssertNotNil(TestData.queue(.single(same.id), language: .am)[0].meaningClip)
    }

    // Test 13.
    func testMissingClipIsLeftOutQuietly() {
        var paths = TestData.allClips.paths
        paths.remove(Clip.original(62)); paths.remove(Clip.meaning(1, .en))
        let lib = ClipLibrary(paths: paths)
        let ids = Set(TestData.queue(library: lib).map(\.id))
        XCTAssertFalse(ids.contains(62)); XCTAssertFalse(ids.contains(1))
        XCTAssertEqual(ids.count, 599)
        let o = QueueOptions()
        XCTAssertFalse(QueueBuilder.hasSound(c.entry(62)!, o, lib))
        XCTAssertTrue(QueueBuilder.hasSound(c.entry(2)!, o, lib))
        XCTAssertTrue(TestData.queue(library: ClipLibrary(paths: [])).isEmpty)
    }

    // Test 17, the play part.
    func testFreeVersionPlaysItsThreeCategories() {
        let free = TestData.queue(isFull: false)
        XCTAssertEqual(Set(free.map(\.entry.themeOrder)), [1, 3, 7])
        XCTAssertEqual(Access.freeCount(c), 58)
        let access = Access(isFull: false)
        XCTAssertTrue(access.detailOpen(c.entry(1)!))
        XCTAssertFalse(access.detailOpen(c.entry(62)!))
        XCTAssertFalse(access.categoryOpen(10))
        XCTAssertTrue(Access(isFull: true).detailOpen(c.entry(62)!))
        // Any single name can still be heard from its page.
        XCTAssertEqual(TestData.queue(.single(62), isFull: false).count, 1)
    }

    func testPurchaseState() {
        XCTAssertEqual(PurchaseState.from(ownedProductIDs: []), .free)
        XCTAssertEqual(PurchaseState.from(ownedProductIDs: ["other"]), .free)
        XCTAssertEqual(PurchaseState.from(ownedProductIDs: [AppConfig.fullVersionProductID]), .full)
        XCTAssertFalse(PurchaseState.unknown.isFull)
    }
}

final class TimingTests: XCTestCase {
    func item(_ id: Int, hear: HearMode = .both, scope: QueueScope? = nil) -> QueueItem {
        TestData.queue(scope ?? .single(id), hear: hear)[0]
    }

    // Test 8.
    func testMeaningStartsAfterThreeSlots() {
        let plan = Timing.plan(item: item(62), leadDuration: 2.0, meaningDuration: 1.2, repeats: 3, pace: .normal, bell: true)
        XCTAssertEqual(plan.start(of: .meaning)!, 2.0 + 3 * 3.0, accuracy: 0.0001)
        XCTAssertEqual(plan.segments.filter { $0.bell }.count, 3)
        XCTAssertEqual(plan.total, 2.0 + 9.0 + 1.2 + 1.0, accuracy: 0.0001)
        // A short clip still gets 2 seconds for each repeat.
        let short = Timing.plan(item: item(62), leadDuration: 0.8, meaningDuration: 1.2, repeats: 3, pace: .normal, bell: true)
        XCTAssertEqual(short.start(of: .meaning)!, 0.8 + 3 * 2.0, accuracy: 0.0001)
    }

    func testListenOnlyHasNoRepeatTimeAndNoBell() {
        let plan = Timing.plan(item: item(62), leadDuration: 2.0, meaningDuration: 1.2, repeats: 0, pace: .slow, bell: true)
        XCTAssertEqual(plan.start(of: .meaning)!, 2.0, accuracy: 0.0001)
        XCTAssertFalse(plan.segments.contains { $0.bell })
    }

    func testPaceNumbers() {
        XCTAssertEqual(Timing.slot(clip: 4, pace: .slow), 8)
        XCTAssertEqual(Timing.slot(clip: 4, pace: .normal), 6)
        XCTAssertEqual(Timing.slot(clip: 4, pace: .fast), 4.8, accuracy: 0.0001)
        XCTAssertEqual(Timing.slot(clip: 1, pace: .fast), 2)
    }

    func testCategoryTitleComesFirst() {
        let first = item(1, scope: .category(1))
        XCTAssertTrue(first.startsCategory)
        let plan = Timing.plan(item: first, leadDuration: 1, meaningDuration: 1, titleClip: Clip.category(1, .en),
                               titleDuration: 1.5, repeats: 1, pace: .normal, bell: true)
        XCTAssertEqual(plan.segments.map(\.phase), [.title, .listen, .repeating(1), .meaning, .pause])
        XCTAssertEqual(plan.start(of: .listen)!, Timing.titleLead + 1.5 + Timing.titleTail, accuracy: 0.0001)
        XCTAssertEqual(plan.segment(at: 0.2)?.phase, .title)
    }

    func testMyLanguageOnlyTimesTheSlotsFromTheShortLine() {
        let mine = item(62, hear: .mine)
        let plan = Timing.plan(item: mine, leadDuration: 3.0, meaningDuration: nil, repeats: 2, pace: .slow, bell: false)
        XCTAssertEqual(plan.segments.map(\.phase), [.listen, .repeating(1), .repeating(2), .pause])
        XCTAssertEqual(plan.segments[0].clip, Clip.meaning(62, .en))
        XCTAssertEqual(plan.total, 3 + 2 * 6 + 1, accuracy: 0.0001)
    }
}

final class DailyTests: XCTestCase {
    let c = TestData.catalog
    var utc: Calendar { var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "UTC")!; return cal }
    func day(_ y: Int, _ m: Int, _ d: Int) -> Date { utc.date(from: DateComponents(year: y, month: m, day: d, hour: 12))! }

    func testTheDailyOrder() {
        let pool = DailyName.pool(c, library: TestData.allClips)
        XCTAssertEqual(pool.count, 326)   // 335 verified names less 9 signs
        XCTAssertTrue(pool.allSatisfy { $0.verified && !$0.isSign })
        for (a, b) in zip(pool, pool.dropFirst()) {
            let ka = (a.id * 37) % 101, kb = (b.id * 37) % 101
            XCTAssertTrue(ka < kb || (ka == kb && a.id < b.id))
        }
        XCTAssertEqual(pool.first?.id, 101)
    }

    func testTheSameNameForTheSameDay() {
        let pool = DailyName.pool(c, library: TestData.allClips)
        let pick = { DailyName.name(on: $0, catalog: self.c, library: TestData.allClips, calendar: self.utc)! }
        XCTAssertEqual(pick(day(2027, 1, 1)).id, pool[0].id)
        XCTAssertEqual(pick(day(2027, 1, 2)).id, pool[1].id)
        XCTAssertEqual(pick(day(2027, 1, 1 + 0)).id, pick(utc.date(byAdding: .day, value: pool.count, to: day(2027, 1, 1))!).id)
        XCTAssertEqual(pick(day(2026, 12, 31)).id, pool[pool.count - 1].id)   // before the first day it still works
    }

    func testOnlyNamesWithSound() {
        let lib = ClipLibrary(paths: [Clip.original(1), Clip.original(62), Clip.original(300)])
        XCTAssertEqual(Set(DailyName.pool(c, library: lib).map(\.id)), [1, 62])
    }
}

final class WordsTests: XCTestCase {
    func testEveryWordHasBothLanguages() {
        XCTAssertGreaterThanOrEqual(Words.table.count, 91)
        for (key, w) in Words.table {
            XCTAssertFalse((w[.en] ?? "").isEmpty, key); XCTAssertFalse((w[.am] ?? "").isEmpty, key)
        }
        XCTAssertEqual(Words.text("tab_pray", .am), "ጸሎት")
        XCTAssertEqual(Words.text("counter", .en, ["n": "2", "total": "3"]), "2 of 3")
        XCTAssertEqual(Words.text("counter", .am, ["n": "2", "total": "3"]), "2 ከ3")
        XCTAssertEqual(Words.text("remove", .am), "Remove")   // a missing Amharic word shows the English
    }

    func testPlaceholdersMatchInBothLanguages() {
        for (key, w) in Words.table where w[.am] != "TODO-AM" {
            let find = { (s: String) in Set(s.split(separator: "{").dropFirst().compactMap { $0.split(separator: "}").first.map(String.init) }) }
            XCTAssertEqual(find(w[.en]!), find(w[.am]!), key)
        }
    }

    func testAboutPage() {
        XCTAssertEqual(AboutText.sections(.en).count, 10)
        XCTAssertEqual(AboutText.sections(.am).count, 10)
        XCTAssertEqual(AboutText.sections(.en).map { $0.blocks.count }, AboutText.sections(.am).map { $0.blocks.count })
        XCTAssertTrue(AboutText.privacy(.en).hasPrefix(AppConfig.appName + " does not collect"))
        XCTAssertFalse(AboutText.privacy(.am).contains("[የመተግበሪያው ስም]"))
    }
}

final class SearchAndProgressTests: XCTestCase {
    let c = TestData.catalog

    func testSearchIgnoresCapitalsAndAccents() {
        let find = { (t: String) in NameSearch.filter(self.c.entries, NameFilter(text: t)).map(\.id) }
        XCTAssertTrue(find("YESHUA").contains(1))
        XCTAssertTrue(find("artos tes zoes").contains(62))       // ho Artos tēs zōēs
        XCTAssertTrue(find("αρτος").contains(62))                // ὁ Ἄρτος
        XCTAssertTrue(find("የሕይወት እንጀራ").contains(62))
        XCTAssertTrue(find("bread of life").contains(62))
        XCTAssertEqual(find("").count, 632)
    }

    func testFilters() {
        XCTAssertEqual(NameSearch.filter(c.entries, NameFilter(verified: true)).count, 335)
        XCTAssertEqual(NameSearch.filter(c.entries, NameFilter(verified: false)).count, 297)
        XCTAssertEqual(NameSearch.filter(c.entries, NameFilter(category: 7)).count, 10)
        XCTAssertEqual(NameSearch.filter(c.entries, NameFilter(language: "Arabic")).count, c.entries.filter { $0.language == "Arabic" }.count)
    }

    func testDaysOfPrayerCountEachDayOnce() {
        var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "UTC")!
        var days = PrayerDays()
        let d1 = cal.date(from: DateComponents(year: 2027, month: 3, day: 1, hour: 6))!
        XCTAssertTrue(days.record(d1, calendar: cal))
        XCTAssertFalse(days.record(d1.addingTimeInterval(3600), calendar: cal))
        XCTAssertTrue(days.record(d1.addingTimeInterval(5 * 86400), calendar: cal))
        XCTAssertEqual(days.count, 2)
    }

    func testThePlaceIsSavedAndRead() throws {
        let place = SavedPlace(scope: .category(5), currentID: 120)
        let back = try JSONDecoder().decode(SavedPlace.self, from: JSONEncoder().encode(place))
        XCTAssertEqual(back, place)
    }
}

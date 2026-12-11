#if canImport(UIKit)
import XCTest
import CoreText
import UIKit
@testable import NamesOfJesus

/// Tests that need the iPhone: fonts, the bundled files and the sound engine.
final class LetterTests: XCTestCase {
    func testEveryBundledFontLoads() {
        for script in ["Latin", "Ethiopic", "Hebrew", "Syriac", "Arabic", "Coptic", "Gothic", "Armenian", "Georgian", "Han"] {
            let name = NameFont.postScriptName(script: script)!
            XCTAssertNotNil(UIFont(name: name, size: 20), "font for \(script): \(name)")
        }
        XCTAssertNotNil(UIFont(name: "NotoSerifEthiopic-SemiBold", size: 20))
    }

    // Test 2 of section 20: every name draws with no empty boxes.
    func testEveryNameDrawsWithNoEmptyBoxes() {
        for e in TestData.catalog.entries {
            let font = NameFont.uiFont(script: e.script, size: 40)
            let text = NSAttributedString(string: e.original, attributes: [.font: font])
            let line = CTLineCreateWithAttributedString(text)
            for run in CTLineGetGlyphRuns(line) as! [CTRun] {
                let count = CTRunGetGlyphCount(run)
                var glyphs = [CGGlyph](repeating: 0, count: count)
                CTRunGetGlyphs(run, CFRange(location: 0, length: 0), &glyphs)
                XCTAssertFalse(glyphs.contains(0), "id \(e.id) \(e.original): a letter has no glyph")
                let attributes = CTRunGetAttributes(run) as NSDictionary
                if let used = attributes[kCTFontAttributeName as String] {
                    let name = CTFontCopyPostScriptName(used as! CTFont) as String
                    XCTAssertFalse(name.contains("LastResort"), "id \(e.id) \(e.original): drawn with the empty box font")
                }
            }
        }
    }
}

@MainActor
final class BundleTests: XCTestCase {
    func testTheDataFileIsInTheApp() {
        let model = AppModel()
        XCTAssertEqual(model.catalog.entries.count, 632)
        XCTAssertFalse(FontLicense.text.isEmpty)
    }

    func testSettingsAreRememberedOnThePhone() {
        let name = "settings-test"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        let a = AppSettings(store: defaults)
        XCTAssertEqual(a.repeatCount, 3); XCTAssertEqual(a.hear, .both); XCTAssertEqual(a.musicChoice, .none)
        XCTAssertEqual(a.musicVolume, 0.25); XCTAssertFalse(a.verifiedOnly); XCTAssertFalse(a.reminderOn)
        XCTAssertEqual(a.reminderHour, 7)
        a.language = .am; a.repeatCount = 41; a.musicChoice = .mine; a.toggleFavorite(62); a.timer = .minutes(15)
        a.savedPlace = SavedPlace(scope: .category(3), currentID: 40)
        let b = AppSettings(store: defaults)
        XCTAssertEqual(b.language, .am); XCTAssertEqual(b.repeatCount, 41); XCTAssertEqual(b.musicChoice, .mine)
        XCTAssertEqual(b.favorites, [62]); XCTAssertEqual(b.timer, .minutes(15))
        XCTAssertEqual(b.savedPlace, SavedPlace(scope: .category(3), currentID: 40))
        XCTAssertEqual(b.t("tab_pray"), "ጸሎት")
        // With the owner's tracks in the app, a new user starts with App music.
        defaults.removePersistentDomain(forName: name)
        XCTAssertEqual(AppSettings(store: defaults, hasAppMusic: true).musicChoice, .app)
    }

    func testTheBellAndSilence() {
        let bell = Sound.bell()
        XCTAssertEqual(Sound.seconds(bell), 2.0, accuracy: 0.01)
        let slot = Sound.placed(bell, total: 3.0)
        XCTAssertEqual(Sound.seconds(slot), 3.0, accuracy: 0.01)
        XCTAssertEqual(Sound.seconds(Sound.placed(bell, total: 0.5)), 0.5, accuracy: 0.01)
    }
}

/// The player, driven with no screen. Uses the clips bundled with the app.
@MainActor
final class PlayerTests: XCTestCase {
    private func makePlayer(_ change: (AppSettings) -> Void = { _ in }) throws -> (PrayerPlayer, AppSettings) {
        let name = "player-test"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        let settings = AppSettings(store: defaults)
        settings.repeatCount = 0
        change(settings)
        let audio = AudioFolder.bundled()
        try XCTSkipIf(audio.library.paths.isEmpty, "no sound clips in this build")
        let player = PrayerPlayer(catalog: TestData.catalog, audio: audio, settings: settings)
        player.isFull = { true }
        return (player, settings)
    }

    private func wait(_ seconds: Double, until done: @escaping () -> Bool) async {
        let end = Date().addingTimeInterval(seconds)
        while !done() && Date() < end { try? await Task.sleep(nanoseconds: 100_000_000) }
    }

    func testOneNamePlaysToTheEndCard() async throws {
        let (player, settings) = try makePlayer()
        try XCTSkipUnless(player.play(.single(62)), "the simulator has no sound output")
        XCTAssertTrue(player.isActive); XCTAssertTrue(player.isPlaying)
        XCTAssertEqual(player.current?.id, 62)
        XCTAssertNil(settings.savedPlace)   // one name from its page does not move the place in the prayer
        await wait(40) { player.ended != nil }
        XCTAssertEqual(player.ended?.names, 1)
        XCTAssertFalse(player.isActive)
        XCTAssertEqual(settings.prayerDays.count, 1)
        XCTAssertNil(settings.savedPlace)
    }

    func testPauseHoldsThePlaceAndNextMovesOn() async throws {
        let (player, settings) = try makePlayer { $0.repeatCount = 3 }
        try XCTSkipUnless(player.play(.category(7)), "the simulator has no sound output")
        XCTAssertEqual(player.queue.count, 10)
        XCTAssertEqual(player.index, 0)
        XCTAssertEqual(settings.savedPlace, SavedPlace(scope: .category(7), currentID: player.queue[0].id))
        player.pause()
        XCTAssertFalse(player.isPlaying); XCTAssertTrue(player.isActive)
        player.next()
        XCTAssertEqual(player.index, 1)
        player.previous()
        XCTAssertEqual(player.index, 0)
        player.resume()
        XCTAssertTrue(player.isPlaying)
        player.stop()
        XCTAssertFalse(player.isActive)
    }

    func testTapsCountTheRepeats() async throws {
        let (player, _) = try makePlayer { $0.repeatCount = 2; $0.countMode = .tap; $0.hear = .original }
        try XCTSkipUnless(player.play(.single(62)), "the simulator has no sound output")
        await wait(20) { player.waitingForTap }
        XCTAssertTrue(player.waitingForTap, "the app waits for the first tap")
        XCTAssertEqual(player.phase, .repeating(1))
        // It keeps waiting: no time limit while the screen is open.
        try? await Task.sleep(nanoseconds: 3_500_000_000)
        XCTAssertTrue(player.waitingForTap)
        player.tapRepeat()
        XCTAssertEqual(player.phase, .repeating(2))
        XCTAssertTrue(player.waitingForTap)
        player.tapRepeat()
        XCTAssertFalse(player.waitingForTap)
        await wait(30) { player.ended != nil }
        XCTAssertEqual(player.ended?.names, 1)
    }

    func testTheTimerEndsThePrayerAfterTheCurrentName() async throws {
        let (player, settings) = try makePlayer { $0.hear = .original }
        try XCTSkipUnless(player.play(.category(7)), "the simulator has no sound output")
        player.timer = .endOfCategory
        XCTAssertEqual(player.timer, .endOfCategory)
        player.timer = .minutes(0)          // time is already up: the current name is finished, then the prayer ends
        await wait(40) { player.ended != nil }
        XCTAssertEqual(player.ended?.names, 1)
        XCTAssertEqual(settings.savedPlace, SavedPlace(scope: .category(7), currentID: player.queue[1].id))
    }

    func testVerifiedOnlyChangesTheQueueDuringAPrayer() throws {
        let (player, settings) = try makePlayer()
        try XCTSkipUnless(player.play(.all), "the simulator has no sound output")
        let before = player.queue.count
        settings.verifiedOnly = true
        player.settingsChanged()
        XCTAssertLessThan(player.queue.count, before)
        XCTAssertTrue(player.queue.allSatisfy(\.entry.verified))
        player.stop()
    }

    func testAMissingClipShowsNoSoundAndNeverPlays() throws {
        let settings = AppSettings(store: UserDefaults(suiteName: "player-test-empty")!)
        let empty = AudioFolder(root: FileManager.default.temporaryDirectory.appendingPathComponent("no-audio-here"))
        let player = PrayerPlayer(catalog: TestData.catalog, audio: empty, settings: settings)
        XCTAssertFalse(player.hasSound(TestData.catalog.entry(62)!))
        XCTAssertFalse(player.play(.all))
        XCTAssertFalse(player.isActive)
    }
}
#endif

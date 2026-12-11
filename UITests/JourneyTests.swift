import XCTest

/// Screen tests: first launch, play and pause, language change, and the full version page.
/// Each one also saves pictures of the screens it passes through.
final class JourneyTests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private func launch(_ extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTest"] + extra
        app.launch()
        return app
    }

    private func snap(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    private func wait(_ element: XCUIElement, _ what: String, seconds: Double = 12) {
        XCTAssertTrue(element.waitForExistence(timeout: seconds), "\(what) did not appear")
    }

    func testFirstLaunch() {
        let app = launch(["-uiTestFresh"])
        wait(app.buttons["lang_english"], "the English button")
        XCTAssertTrue(app.buttons["lang_amharic"].exists)
        snap(app, "01-language")
        app.buttons["lang_english"].tap()
        wait(app.buttons["beginButton"], "the Begin button")
        XCTAssertTrue(app.staticTexts["Press Play. Listen. Repeat. Hear the meaning."].exists)
        snap(app, "02-intro")
        app.buttons["beginButton"].tap()
        wait(app.buttons["playButton"], "the Play button")
        XCTAssertTrue(app.staticTexts["Peace be with you"].exists)
        snap(app, "03-pray")
    }

    func testPlayAndPause() {
        let app = launch()
        wait(app.buttons["playButton"], "the Play button")
        app.buttons["playButton"].tap()
        let playPause = app.buttons["playPause"]
        wait(playPause, "the player")
        XCTAssertEqual(playPause.label, "Pause")
        wait(app.staticTexts["queuePlace"], "the place in the queue")
        sleep(4)
        snap(app, "04-player")
        playPause.tap()
        XCTAssertEqual(playPause.label, "Play")
        playPause.tap()
        XCTAssertEqual(playPause.label, "Pause")
        app.buttons["nextName"].tap()
        sleep(2)
        snap(app, "05-player-next")
        app.buttons["playerClose"].tap()
        wait(app.buttons["miniPlayer"], "the small player bar")
        snap(app, "06-mini-player")
    }

    func testLanguageChange() {
        let app = launch()
        wait(app.buttons["tab_more"], "the More tab")
        XCTAssertEqual(app.buttons["tab_pray"].label, "Pray")
        app.buttons["tab_more"].tap()
        snap(app, "07-more")
        let picker = app.segmentedControls["languagePicker"]
        for _ in 0..<8 where !picker.isHittable { app.swipeUp() }
        wait(picker, "the language choice")
        picker.buttons["አማርኛ"].tap()
        XCTAssertEqual(app.buttons["tab_pray"].label, "ጸሎት")
        XCTAssertEqual(app.buttons["tab_names"].label, "ስሞች")
        snap(app, "08-more-amharic")
        app.buttons["tab_pray"].tap()
        wait(app.staticTexts["ሰላም ለእርስዎ ይሁን"], "the Amharic greeting")
        snap(app, "09-pray-amharic")
        app.buttons["tab_names"].tap()
        wait(app.buttons["name_1"], "the first name")
        snap(app, "10-names-amharic")
    }

    func testFullVersionPage() {
        let app = launch()
        wait(app.buttons["playButton"], "the Play button")
        // A category outside the free three opens the full version page.
        let locked = app.buttons["category_2"]
        for _ in 0..<6 where !locked.isHittable { app.swipeUp() }
        locked.tap()
        wait(app.staticTexts["unlockTitle"], "the full version page")
        XCTAssertTrue(app.buttons["unlockButton"].exists)
        XCTAssertTrue(app.buttons["restoreButton"].exists)
        snap(app, "11-full-version")
        app.buttons["unlockClose"].tap()
        // A name outside the free categories shows its badge and the locked line.
        app.buttons["tab_names"].tap()
        let field = app.textFields["searchField"]
        wait(field, "the search field")
        field.tap()
        field.typeText("Artos tes zoes")
        let row = app.buttons["name_62"]
        wait(row, "the Bread of life")
        row.tap()
        wait(app.staticTexts["historyLocked"], "the locked history line")
        XCTAssertTrue(app.descendants(matching: .any)["badgeVerified"].exists)
        snap(app, "12-name-page-free")
    }

    func testTheFullVersionOpensEverything() {
        let app = launch(["-uiTestFull"])
        app.buttons["tab_names"].tap()
        let row = app.buttons["name_1"]
        wait(row, "the first name")
        row.tap()
        wait(app.descendants(matching: .any)["badgeVerified"], "the Verified source badge")
        XCTAssertFalse(app.staticTexts["historyLocked"].exists)
        snap(app, "13-name-page")
    }
}

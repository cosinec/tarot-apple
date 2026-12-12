import XCTest

/// Renders the App Store screenshots in 繁體中文. Skipped unless the runner sets
/// `TAROT_APPSTORE_SCREENSHOT_DIR` (pass it as `TEST_RUNNER_TAROT_APPSTORE_SCREENSHOT_DIR` to xcodebuild),
/// so the regular CI smoke run is unaffected.
final class AppStoreScreenshotTests: XCTestCase {
    private var outputDir: URL?

    override func setUpWithError() throws {
        continueAfterFailure = false
        guard let dir = ProcessInfo.processInfo.environment["TAROT_APPSTORE_SCREENSHOT_DIR"], !dir.isEmpty else {
            throw XCTSkip("App Store screenshots are only rendered by ci/capture_app_store_screenshots.sh")
        }
        let url = URL(fileURLWithPath: dir, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        outputDir = url
    }

    @MainActor
    func testCaptureAppStoreScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments += ["--ui-testing", "-AppleLanguages", "(zh-Hant-TW)", "-AppleLocale", "zh_TW"]
        app.launch()

        let guestBtn = app.buttons["tarot.auth.continueAsGuest"]
        if guestBtn.waitForExistence(timeout: 6) {
            swipeUntilHittable(guestBtn, in: app)
            guestBtn.tap()
        }
        XCTAssertTrue(app.descendants(matching: .any)["tarot.floating.tabbar"].firstMatch.waitForExistence(timeout: 15))

        // 1. Home with a real question picked from the career suggestions (no keyboard on screen).
        let careerTopic = app.buttons["tarot.home.topic.career"]
        if careerTopic.waitForExistence(timeout: 8) { careerTopic.tap() }
        let preset = app.buttons["tarot.home.preset.career_0"]
        if reveal(preset, in: app) { preset.tap() }
        let threeCards = app.buttons["tarot.home.depth.story-three"]
        if reveal(threeCards, in: app), !threeCards.isSelected { threeCards.tap() }
        scrollToTop(app)
        sleep(1)
        save("01-home", app)

        // 2. Drawing table mid-way through a 3-card reading.
        let start = app.buttons["tarot.home.startQuestionDraw"]
        XCTAssertTrue(reveal(start, in: app), "start button must be reachable")
        start.tap()

        let picks = [0, 26, 1]
        for (order, index) in picks.enumerated() {
            let card = app.buttons["tarot.fan.card.\(index)"]
            XCTAssertTrue(card.waitForExistence(timeout: 8), "card \(index) must be on the table")
            card.tap()
            if order == 1 {
                sleep(2)
                save("02-draw", app)
            }
        }

        // 3. The answer for that question.
        let firstSlot = app.buttons["tarot.reveal.slot.0"]
        XCTAssertTrue(firstSlot.waitForExistence(timeout: 10))
        sleep(2)
        save("03-reveal", app)
        firstSlot.tap()
        XCTAssertTrue(app.descendants(matching: .any)["tarot.answer.hero"].firstMatch.waitForExistence(timeout: 8))
        sleep(1)
        save("04-answer", app)

        // 4. Card meanings.
        let askAnother = app.buttons["tarot.ritual.askAnother"]
        swipeUntilHittable(askAnother, in: app, maxSwipes: 16)
        if askAnother.exists && askAnother.isHittable { askAnother.tap() }
        let compendiumTab = app.buttons["tarot.tab.compendium"]
        XCTAssertTrue(compendiumTab.waitForExistence(timeout: 8))
        compendiumTab.tap()
        sleep(1)
        save("05-compendium", app)

        let hangedMan = app.buttons["tarot.compendium.card.major-12"]
        if reveal(hangedMan, in: app) {
            hangedMan.tap()
            sleep(2)
            save("06-card-detail", app)
            let close = app.buttons["tarot.cardDetail.close"]
            if close.waitForExistence(timeout: 3) { close.tap() }
        }

        // 5. Journal with the saved reading.
        let journalTab = app.buttons["tarot.tab.journal"]
        XCTAssertTrue(journalTab.waitForExistence(timeout: 8))
        journalTab.tap()
        sleep(1)
        save("07-journal", app)
    }

    @MainActor
    private func save(_ name: String, _ app: XCUIApplication) {
        guard let outputDir else { return }
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        let url = outputDir.appendingPathComponent("\(name).png")
        XCTAssertNoThrow(try shot.pngRepresentation.write(to: url))
    }

    /// Scrolls down, then back up, until the element is on screen and hittable.
    @MainActor
    @discardableResult
    private func reveal(_ element: XCUIElement, in app: XCUIApplication) -> Bool {
        if element.waitForExistence(timeout: 2) && element.isHittable { return true }
        for _ in 0..<5 {
            app.swipeUp(velocity: .slow)
            if element.exists && element.isHittable { return true }
        }
        for _ in 0..<8 {
            app.swipeDown(velocity: .slow)
            if element.exists && element.isHittable { return true }
        }
        return element.exists && element.isHittable
    }

    @MainActor
    private func scrollToTop(_ app: XCUIApplication) {
        for _ in 0..<4 { app.swipeDown(velocity: .fast) }
    }

    @MainActor
    private func swipeUntilHittable(_ element: XCUIElement, in app: XCUIApplication, maxSwipes: Int = 4) {
        var swipes = 0
        while (!element.exists || !element.isHittable) && swipes < maxSwipes {
            app.swipeUp()
            swipes += 1
        }
    }
}

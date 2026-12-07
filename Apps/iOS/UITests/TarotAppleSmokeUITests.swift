import XCTest

final class TarotAppleSmokeUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunchSwitchTabsAndVerifyDormantAIIsInvisible() throws {
        let app = XCUIApplication()
        app.launchArguments.append("--ui-testing")
        app.launch()

        let rootTabBar = app.otherElements["tarot.floating.tabbar"]
        XCTAssertTrue(rootTabBar.waitForExistence(timeout: 15), "Floating Liquid Glass tab bar must appear on launch")

        // Ensure dormant AI & Membership entries are strictly invisible in user-facing UI
        XCTAssertFalse(app.buttons["tarot.ai.chat.entry"].exists, "Dormant AI entry must never be visible when disabled")
        XCTAssertFalse(app.buttons["tarot.membership.entry"].exists, "Dormant Membership UI must never be visible when disabled")

        // Navigate across all 4 core tabs smoothly
        for tabId in ["tarot.tab.compendium", "tarot.tab.playground", "tarot.tab.journal", "tarot.tab.sanctuary"] {
            let tabButton = app.buttons[tabId]
            XCTAssertTrue(tabButton.waitForExistence(timeout: 8), "Expected tab button \(tabId)")
            tabButton.tap()
        }
    }
}

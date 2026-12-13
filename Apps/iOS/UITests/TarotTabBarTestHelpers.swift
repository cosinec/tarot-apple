import XCTest

/// The root uses the system TabView, so tab items are native tab bar buttons found by their title.
extension XCUIApplication {
    private static let tabTitles: [String: [String]] = [
        "sanctuary": ["抽牌", "Draw"],
        "compendium": ["牌义", "牌義", "Cards"],
        "playground": ["探索", "Explore"],
        "journal": ["记录", "紀錄", "Journal"],
    ]

    /// Native tab item for `sanctuary`, `compendium`, `playground` or `journal`.
    func tarotTab(_ key: String) -> XCUIElement {
        let titles = Self.tabTitles[key] ?? []
        let predicate = NSPredicate(format: "label IN %@ OR identifier == %@", titles, "tarot.tab.\(key)")
        let inTabBar = tabBars.buttons.matching(predicate).firstMatch
        if inTabBar.exists { return inTabBar }
        // iOS 26 shrinks the tab bar to the selected tab while scrolling down; tap it to expand.
        let minimized = tabBars.buttons.firstMatch
        if minimized.exists && minimized.isHittable {
            minimized.tap()
            _ = inTabBar.waitForExistence(timeout: 2)
            if inTabBar.exists { return inTabBar }
        }
        return buttons.matching(predicate).firstMatch
    }

    /// Present once the main screen (top bar + tabs) is on screen.
    var tarotRootChrome: XCUIElement {
        buttons["tarot.settings.button"].firstMatch
    }
}

import XCTest

final class TarotAppleSmokeUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    private func scrollToElementIfNeeded(
        _ element: XCUIElement,
        in app: XCUIApplication,
        maxSwipes: Int = 6
    ) {
        var swipes = 0
        while (!element.exists || !element.isHittable) && swipes < maxSwipes {
            app.swipeUp()
            swipes += 1
        }
    }

    @MainActor
    private func scrollDownToElementIfNeeded(
        _ element: XCUIElement,
        in app: XCUIApplication,
        maxSwipes: Int = 3
    ) {
        var swipes = 0
        while (!element.exists || !element.isHittable) && swipes < maxSwipes {
            app.swipeDown()
            swipes += 1
        }
    }

    /// Taps a text field until it actually owns keyboard focus, then types. On iOS 27 Simulators a tap
    /// issued while a dismissing sheet is still animating can land without making the field first responder.
    @MainActor
    private func focusAndType(_ field: XCUIElement, text: String, attempts: Int = 4) {
        func hasFocus() -> Bool {
            (field.value(forKey: "hasKeyboardFocus") as? Bool) ?? false
        }
        var attempt = 0
        while !hasFocus() && attempt < attempts {
            if field.isHittable {
                field.tap()
            } else {
                field.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            }
            attempt += 1
            let focused = expectation(for: NSPredicate { _, _ in hasFocus() }, evaluatedWith: nil)
            _ = XCTWaiter.wait(for: [focused], timeout: 1.5)
        }
        XCTAssertTrue(hasFocus(), "\(field.identifier) must own keyboard focus before typing")
        field.typeText(text)
    }

    @MainActor
    private func attachScreenshot(named name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    private func dismissWelcomeAuthGateAsGuestIfPresent(in app: XCUIApplication) {
        let guestBtn = app.buttons["tarot.auth.continueAsGuest"]
        if guestBtn.waitForExistence(timeout: 6) {
            scrollToElementIfNeeded(guestBtn, in: app, maxSwipes: 3)
            guestBtn.tap()
        }
    }

    @MainActor
    func testQuestionFirstDivinationTopicChipsGuidedCardDrawAndDirectAnswerEndToEnd() throws {
        let app = XCUIApplication()
        app.launchArguments.append("--ui-testing")
        app.launch()

        dismissWelcomeAuthGateAsGuestIfPresent(in: app)

        let rootTabBar = app.descendants(matching: .any)["tarot.floating.tabbar"].firstMatch
        XCTAssertTrue(rootTabBar.waitForExistence(timeout: 15), "Floating Liquid Glass tab bar must appear after dismissing Welcome Auth Gate")

        // 1. Dormant AI & Membership entries must remain strictly invisible
        XCTAssertFalse(app.buttons["tarot.ai.chat.entry"].exists, "Dormant AI entry must never be visible when disabled")
        XCTAssertFalse(app.buttons["tarot.membership.entry"].exists, "Dormant Membership UI must never be visible when disabled")

        attachScreenshot(named: "01-Home-QuestionConsole-General")

        // 2. Verify Home Topic Chips produce immediate visible UI updates across all 6 life topics
        let generalPreset = app.buttons["tarot.home.preset.general_0"]
        XCTAssertTrue(generalPreset.waitForExistence(timeout: 8), "Default General preset question must appear on launch")

        let topicChecks: [(topicId: String, expectedPresetId: String)] = [
            ("love", "tarot.home.preset.love_0"),
            ("career", "tarot.home.preset.career_0"),
            ("wealth", "tarot.home.preset.wealth_0"),
            ("growth", "tarot.home.preset.growth_0"),
            ("decision", "tarot.home.preset.decision_0"),
        ]

        for check in topicChecks {
            let topicBtn = app.buttons["tarot.home.topic.\(check.topicId)"]
            XCTAssertTrue(topicBtn.waitForExistence(timeout: 5), "Missing topic button \(check.topicId)")
            topicBtn.tap()
            XCTAssertTrue(topicBtn.isSelected, "Tapped topic \(check.topicId) must show as selected")

            let expectedPreset = app.buttons[check.expectedPresetId]
            XCTAssertTrue(
                expectedPreset.waitForExistence(timeout: 5),
                "Tapping topic \(check.topicId) must immediately update preset questions to \(check.expectedPresetId)"
            )
        }

        XCTAssertFalse(generalPreset.exists, "General preset must disappear after switching to Crossroads topic")

        attachScreenshot(named: "02-Home-TopicSwitched-Crossroads")

        // 3. Verify Home 4-Deck Visual Showcase is immediately visible & hittable ABOVE THE FOLD before any scrolling
        let homeMarseilleDeckBtn = app.buttons["tarot.home.deck.marseilleCathedral"]
        XCTAssertTrue(
            homeMarseilleDeckBtn.waitForExistence(timeout: 5) && homeMarseilleDeckBtn.isHittable,
            "Home 4-Deck Visual Showcase must be immediately visible and hittable on the first screen without scrolling"
        )
        homeMarseilleDeckBtn.tap()

        // Test that Preset Question Selection & Reading Depth (1 / 3 / 5 cards) operate as two independent options:
        // 1) picking `1 张` and tapping a 5-card preset (`decision_0`) keeps `1 张` selected;
        // 2) picking `5 张` FIRST and then switching across a 1-card preset (`decision_3`), Clear, and `decision_1`
        //    WITHOUT touching the depth selector again still launches the full 5-card Crossroads draw!
        let quickOneChip = app.buttons["tarot.home.depth.quick-one"]
        let storyThreeChip = app.buttons["tarot.home.depth.story-three"]
        let deepFiveChip = app.buttons["tarot.home.depth.deep-five"]
        scrollToElementIfNeeded(quickOneChip, in: app, maxSwipes: 2)
        XCTAssertTrue(storyThreeChip.isSelected, "Default card count must start at 3 cards independently of topic")

        quickOneChip.tap()
        XCTAssertTrue(quickOneChip.isSelected, "Tapping 1-card option must select it")

        let decisionPreset0 = app.buttons["tarot.home.preset.decision_0"]
        scrollToElementIfNeeded(decisionPreset0, in: app, maxSwipes: 2)
        decisionPreset0.tap()
        XCTAssertTrue(quickOneChip.isSelected, "Selecting preset decision_0 must NOT auto-change user's 1-card selection")
        XCTAssertFalse(deepFiveChip.isSelected, "Selecting preset decision_0 must NOT auto-jump card count to 5 cards")

        // Now pick `5 张` BEFORE tapping `decision_3` (a 1-card polar preset), Clear, and `decision_1`
        scrollToElementIfNeeded(deepFiveChip, in: app, maxSwipes: 2)
        deepFiveChip.tap()
        XCTAssertTrue(deepFiveChip.isSelected, "Explicitly tapping 5-card option must select 5 cards")

        let decisionPreset3 = app.buttons["tarot.home.preset.decision_3"]
        scrollToElementIfNeeded(decisionPreset3, in: app, maxSwipes: 2)
        decisionPreset3.tap()
        XCTAssertTrue(deepFiveChip.isSelected, "Tapping 1-card preset decision_3 must NOT overwrite user's 5-card selection")

        let clearQuestionBtn = app.buttons["tarot.home.clearQuestion"]
        XCTAssertTrue(clearQuestionBtn.waitForExistence(timeout: 5), "Clear button must appear once a preset question is selected")
        clearQuestionBtn.tap()
        XCTAssertFalse(clearQuestionBtn.exists, "Clear button must clear the question and hide itself")
        XCTAssertTrue(deepFiveChip.isSelected, "Clearing question text must preserve user's 5-card selection")

        let decisionPreset1 = app.buttons["tarot.home.preset.decision_1"]
        scrollToElementIfNeeded(decisionPreset1, in: app, maxSwipes: 2)
        decisionPreset1.tap()
        XCTAssertTrue(clearQuestionBtn.waitForExistence(timeout: 5), "Second preset selection must populate question box")
        XCTAssertTrue(deepFiveChip.isSelected, "Switching to preset decision_1 must still preserve user's 5-card selection")

        // 4. Launch Dedicated Full-Screen 2D Omni-Directional Card-Drawing Sanctuary directly from Question Console
        let startDrawBtn = app.buttons["tarot.home.startQuestionDraw"]
        scrollToElementIfNeeded(startDrawBtn, in: app, maxSwipes: 2)
        startDrawBtn.tap()

        let questionBanner = app.descendants(matching: .any)["tarot.ritual.questionBanner"].firstMatch
        XCTAssertTrue(questionBanner.waitForExistence(timeout: 8), "Dedicated Card-Drawing Sanctuary must anchor the current prompt HUD at the top")
        XCTAssertFalse(app.staticTexts["你关心的问题"].exists, "Redundant meta-header '你关心的问题' must not appear")

        let drawCanvas = app.descendants(matching: .any)["tarot.draw.canvas"].firstMatch
        XCTAssertTrue(drawCanvas.waitForExistence(timeout: 5), "Dedicated 2D omni-directional 78-card star canvas must exist")

        let drawTray = app.descendants(matching: .any)["tarot.draw.tray"].firstMatch
        XCTAssertTrue(drawTray.waitForExistence(timeout: 5), "Floating bottom 问题组 (Question Group) dock must exist")

        // Verify `decision_1` generates bespoke sub-prompts ("果断出手推进" / "暂缓等待时机") with zero "方案 A / 方案 B / Option A / Option B"
        let slot1Prompt = app.descendants(matching: .any)["tarot.draw.tray.slot.1"].firstMatch
        XCTAssertTrue(slot1Prompt.waitForExistence(timeout: 5))
        let genericOptionPredicate = NSPredicate(
            format: "label CONTAINS '方案 A' OR label CONTAINS '方案 B' OR label CONTAINS[c] 'Option A' OR label CONTAINS[c] 'Option B'"
        )
        XCTAssertFalse(
            app.staticTexts.containing(genericOptionPredicate).firstMatch.exists,
            "Built-in binary question decision_1 must dynamically generate tailored sub-prompts instead of generic '方案 A / 方案 B'"
        )

        // Switch deck edition live inside the Sanctuary HUD (e.g. Thoth Esoteric Prism)
        let drawThothDeckBtn = app.buttons["tarot.draw.deck.thothAlchemy"]
        XCTAssertTrue(drawThothDeckBtn.waitForExistence(timeout: 5), "Sanctuary HUD must allow live switching across 4 Tarot decks")
        drawThothDeckBtn.tap()

        // Exercise 2D omni-directional drag (left/right & up/down) in the unobstructed center star field, then recenter via Reshuffle
        let canvasCenter = app.coordinate(withNormalizedOffset: CGVector(dx: 0.50, dy: 0.38))
        canvasCenter.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.24, dy: 0.38)))
        canvasCenter.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.76, dy: 0.38)))
        canvasCenter.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.50, dy: 0.26)))
        canvasCenter.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.50, dy: 0.50)))

        let reshuffleBtn = app.buttons["tarot.ritual.reshuffle"]
        XCTAssertTrue(reshuffleBtn.waitForExistence(timeout: 5), "Top HUD Reshuffle button must be visible")
        reshuffleBtn.tap()

        let quickDrawBtn = app.buttons["tarot.ritual.quickDraw"]
        XCTAssertTrue(quickDrawBtn.waitForExistence(timeout: 5), "Compact quick-draw button must be accessible in top astral bar")

        // Tap all 5 cards individually on the 2D star canvas (without using quickDraw) to verify:
        // 1) each card flips & lands in the lower Sacred Question Altar, and
        // 2) after tapping the 5th card, the ritual animates and automatically enters the Reading Result screen without stalling!
        let fiveCardDeckIndices = [0, 26, 1, 27, 2]
        for (pickOrder, deckIdx) in fiveCardDeckIndices.enumerated() {
            let fanCard = app.buttons["tarot.fan.card.\(deckIdx)"]
            XCTAssertTrue(fanCard.waitForExistence(timeout: 5), "Center-band 2D card \(deckIdx) must be visible")
            fanCard.tap()

            if pickOrder == 0 {
                let justFlippedBanner = app.descendants(matching: .any)["tarot.draw.justFlippedBanner"].firstMatch
                XCTAssertTrue(
                    justFlippedBanner.waitForExistence(timeout: 5),
                    "Tapping a card must flip & fly it into the lower Question Altar with a 1-line whisper"
                )
            } else if pickOrder == 1 {
                attachScreenshot(named: "03-Dedicated-2D-Sanctuary-3DFlip-QuestionAltar")
            }
        }

        // 5. Verify automatic animated transition after 5th card into Showcase Strip & Direct Plain-Spoken Answer Report
        let firstRevealSlot = app.buttons["tarot.reveal.slot.0"]
        XCTAssertTrue(
            firstRevealSlot.waitForExistence(timeout: 8),
            "Picking all 5 cards individually must automatically animate into the Reading Result screen without hanging"
        )
        firstRevealSlot.tap()

        let answerHero = app.descendants(matching: .any)["tarot.answer.hero"].firstMatch
        XCTAssertTrue(answerHero.waitForExistence(timeout: 8), "Direct Answer Hero must appear immediately without meta-headers")
        XCTAssertFalse(app.staticTexts["你关心的问题"].exists, "Redundant '你关心的问题' label must be completely removed")
        XCTAssertFalse(app.staticTexts["针对你问题的直接回答"].exists, "Redundant '针对你问题的直接回答' label must be completely removed")

        let twoPathsCard = app.descendants(matching: .any)["tarot.answer.twoPaths"].firstMatch
        XCTAssertTrue(twoPathsCard.waitForExistence(timeout: 5), "Two-Path comparison card must render for 5-card Crossroads reading")
        XCTAssertFalse(
            app.staticTexts.containing(genericOptionPredicate).firstMatch.exists,
            "Answer report for decision_1 must use extracted choices ('果断出手推进' vs '暂缓等待时机') instead of generic '方案 A / 方案 B'"
        )

        attachScreenshot(named: "04-Direct-QuestionAnswer-Report")

        XCTAssertFalse(app.buttons["tarot.ai.chat.entry"].exists, "Dormant AI entry must remain invisible on answer report")

        let breakdownCard = app.descendants(matching: .any)["tarot.answer.breakdown"].firstMatch
        XCTAssertTrue(breakdownCard.waitForExistence(timeout: 5), "Plain-language story breakdown card must exist")

        let actionsCard = app.descendants(matching: .any)["tarot.answer.actions"].firstMatch
        XCTAssertTrue(actionsCard.waitForExistence(timeout: 5), "Recommended practical steps card must exist")

        let askAnotherBtn = app.buttons["tarot.ritual.askAnother"]
        scrollToElementIfNeeded(askAnotherBtn, in: app, maxSwipes: 14)
        XCTAssertTrue(askAnotherBtn.waitForExistence(timeout: 5), "Ask Another Question CTA must exist at bottom of report")
        askAnotherBtn.tap()

        // 6. Verify reading was persisted into the Question-First Reading Journal
        let journalTab = app.buttons["tarot.tab.journal"]
        XCTAssertTrue(journalTab.waitForExistence(timeout: 8))
        journalTab.tap()

        XCTAssertFalse(
            app.descendants(matching: .any)["tarot.journal.empty"].firstMatch.exists,
            "Journal must display the newly completed question-answer reading instead of empty state"
        )
        attachScreenshot(named: "05-QuestionFirst-Journal")

        // 7. Tapping a saved record opens its full reading (read-only detail sheet)
        let recordRow = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'tarot.journal.record.'"))
            .firstMatch
        XCTAssertTrue(recordRow.waitForExistence(timeout: 8), "Saved journal record must expose a tappable row")
        recordRow.tap()

        let detailSheet = app.descendants(matching: .any)["tarot.journal.detail"].firstMatch
        XCTAssertTrue(detailSheet.waitForExistence(timeout: 8), "Tapping a journal record must open its full reading detail")
        attachScreenshot(named: "06-Journal-RecordDetail")

        let detailClose = app.buttons["tarot.journal.detail.close"].firstMatch
        XCTAssertTrue(detailClose.waitForExistence(timeout: 5), "Journal detail sheet must have a close control")
        detailClose.tap()
        XCTAssertTrue(detailSheet.waitForNonExistence(timeout: 5), "Closing the journal detail must dismiss the sheet")
    }

    @MainActor
    func testCompendiumFiltersPlaygroundQuizAndSettingsInteractions() throws {
        let app = XCUIApplication()
        app.launchArguments.append("--ui-testing")
        app.launch()

        dismissWelcomeAuthGateAsGuestIfPresent(in: app)

        let rootTabBar = app.descendants(matching: .any)["tarot.floating.tabbar"].firstMatch
        XCTAssertTrue(rootTabBar.waitForExistence(timeout: 15))

        // 1. Compendium progress header, suit filters & card detail modal
        app.buttons["tarot.tab.compendium"].tap()
        let compendiumProgress = app.descendants(matching: .any)["tarot.compendium.progressHeader"].firstMatch
        XCTAssertTrue(compendiumProgress.waitForExistence(timeout: 6), "Relocated 78-card illumination progress header must appear in Compendium")

        let cupsFilter = app.buttons["tarot.compendium.suit.cups"]
        XCTAssertTrue(cupsFilter.waitForExistence(timeout: 6))
        cupsFilter.tap()

        let aceOfCups = app.buttons["tarot.compendium.card.cups-01"]
        XCTAssertTrue(aceOfCups.waitForExistence(timeout: 6), "Filtering by Cups must display Ace of Cups")
        aceOfCups.tap()

        let closeCardDetail = app.buttons["tarot.cardDetail.close"]
        XCTAssertTrue(closeCardDetail.waitForExistence(timeout: 6), "Tapping a compendium card must open CardDetailSheetView")
        closeCardDetail.tap()

        // 2. Playground segmented sections: Intuition Quiz + relocated Classic Spreads + Birth Arcana
        app.buttons["tarot.tab.playground"].tap()
        let quizOption0 = app.buttons["tarot.quiz.option.0"]
        scrollToElementIfNeeded(quizOption0, in: app, maxSwipes: 3)
        XCTAssertTrue(quizOption0.waitForExistence(timeout: 6))
        quizOption0.tap()

        let nextQuizBtn = app.buttons["tarot.quiz.next"]
        scrollToElementIfNeeded(nextQuizBtn, in: app, maxSwipes: 3)
        XCTAssertTrue(nextQuizBtn.waitForExistence(timeout: 6), "Answering quiz option must reveal explanation and Next Trial button")
        nextQuizBtn.tap()

        let spreadsSegBtn = app.buttons["tarot.playground.section.classicSpreads"]
        scrollDownToElementIfNeeded(spreadsSegBtn, in: app, maxSwipes: 3)
        XCTAssertTrue(spreadsSegBtn.waitForExistence(timeout: 5), "Classic Spreads segment must appear in Explore")
        spreadsSegBtn.tap()
        XCTAssertTrue(
            app.buttons["tarot.spread.three-time"].waitForExistence(timeout: 5),
            "Relocated Classic Spreads must render inside Explore tab"
        )

        let birthSegBtn = app.buttons["tarot.playground.section.birthTarot"]
        scrollDownToElementIfNeeded(birthSegBtn, in: app, maxSwipes: 2)
        XCTAssertTrue(birthSegBtn.waitForExistence(timeout: 5))
        birthSegBtn.tap()

        // 3. Settings sheet, user-selectable Font Size presets & Liquid Glass palette switch
        let settingsBtn = app.buttons["tarot.settings.button"]
        XCTAssertTrue(settingsBtn.waitForExistence(timeout: 6))
        settingsBtn.tap()

        let fontPreview = app.descendants(matching: .any)["tarot.settings.fontPreview"].firstMatch
        XCTAssertTrue(fontPreview.waitForExistence(timeout: 6), "Settings must display live Font Size preview card")

        let largeFontBtn = app.buttons["tarot.settings.fontScale.large"]
        let extraLargeFontBtn = app.buttons["tarot.settings.fontScale.extraLarge"]
        let compactFontBtn = app.buttons["tarot.settings.fontScale.compact"]
        XCTAssertTrue(largeFontBtn.waitForExistence(timeout: 6))
        XCTAssertTrue(extraLargeFontBtn.waitForExistence(timeout: 6))
        XCTAssertTrue(compactFontBtn.waitForExistence(timeout: 6))

        extraLargeFontBtn.tap()
        attachScreenshot(named: "09-Settings-FontScale-ExtraLarge")
        compactFontBtn.tap()
        largeFontBtn.tap()

        let lunarDeckBtn = app.buttons["tarot.settings.deck.lunarMinimal"]
        scrollToElementIfNeeded(lunarDeckBtn, in: app, maxSwipes: 4)
        XCTAssertTrue(lunarDeckBtn.waitForExistence(timeout: 6), "Settings must display 4 selectable Tarot Deck Editions")
        lunarDeckBtn.tap()

        let amethystThemeBtn = app.buttons["tarot.settings.theme.nebulaAmethyst"]
        scrollToElementIfNeeded(amethystThemeBtn, in: app, maxSwipes: 5)
        XCTAssertTrue(amethystThemeBtn.waitForExistence(timeout: 6))
        amethystThemeBtn.tap()

        let closeSettingsBtn = app.buttons["tarot.settings.close"]
        XCTAssertTrue(closeSettingsBtn.waitForExistence(timeout: 6))
        closeSettingsBtn.tap()

        app.buttons["tarot.tab.sanctuary"].tap()
        XCTAssertTrue(app.buttons["tarot.home.startQuestionDraw"].waitForExistence(timeout: 6))
        attachScreenshot(named: "10-Home-FontScale-Large")

        let exploreSpreadsLink = app.buttons["tarot.home.exploreSpreadsLink"]
        scrollToElementIfNeeded(exploreSpreadsLink, in: app, maxSwipes: 5)
        if exploreSpreadsLink.exists && exploreSpreadsLink.frame.maxY > app.frame.height - 115 {
            app.swipeUp()
        }
        XCTAssertTrue(exploreSpreadsLink.waitForExistence(timeout: 5), "Home shortcut to Classic Spreads in Explore must exist")
        exploreSpreadsLink.tap()
        XCTAssertTrue(
            app.buttons["tarot.spread.yes-no"].waitForExistence(timeout: 6),
            "Tapping Home Classic Spreads shortcut must open Explore on Classic Spreads"
        )
    }

    @MainActor
    func testAppleAndPhoneAuthenticationGuestMergeAndAccountDeletionEndToEnd() throws {
        let app = XCUIApplication()
        app.launchArguments.append(contentsOf: ["--ui-testing", "--ui-testing-mock-apple-auth", "--enable-phone-login"])
        app.launch()

        // 1. Verify first-launch Welcome Auth Gate presents Sign in with Apple + Phone OTP + Guest escape
        let authOverlay = app.descendants(matching: .any)["tarot.auth.overlay"].firstMatch
        XCTAssertTrue(authOverlay.waitForExistence(timeout: 15), "Welcome Auth Gate must appear on fresh launch")
        XCTAssertTrue(app.buttons["tarot.auth.appleSignIn"].exists, "Sign in with Apple CTA must be visible")
        XCTAssertTrue(app.textFields["tarot.auth.phoneField"].exists, "Phone number input must be visible")
        XCTAssertTrue(app.buttons["tarot.auth.continueAsGuest"].exists, "Continue as Guest option must be visible")

        attachScreenshot(named: "06-Auth-WelcomeGate")

        // 2. Open Terms of Service reader & accept agreement
        let termsBtn = app.buttons["tarot.auth.termsButton"]
        scrollToElementIfNeeded(termsBtn, in: app, maxSwipes: 3)
        XCTAssertTrue(termsBtn.waitForExistence(timeout: 5))
        termsBtn.tap()

        let legalAcceptBtn = app.buttons["tarot.auth.legalAccept"]
        if !legalAcceptBtn.waitForExistence(timeout: 3) {
            // Cold-booted iOS Simulator can consume the first touch while activating the foreground window.
            scrollToElementIfNeeded(termsBtn, in: app, maxSwipes: 2)
            termsBtn.tap()
        }
        XCTAssertTrue(legalAcceptBtn.waitForExistence(timeout: 6), "Legal Terms reader sheet must appear")
        legalAcceptBtn.tap()

        // 3. Complete Phone Number Verification Code (OTP) login
        let phoneField = app.textFields["tarot.auth.phoneField"]
        XCTAssertTrue(phoneField.waitForExistence(timeout: 5))
        focusAndType(phoneField, text: "13800138899")

        let sendOTPBtn = app.buttons["tarot.auth.sendOTP"]
        scrollToElementIfNeeded(sendOTPBtn, in: app, maxSwipes: 2)
        XCTAssertTrue(sendOTPBtn.waitForExistence(timeout: 5))
        sendOTPBtn.tap()

        let autofillOTPBtn = app.buttons["tarot.auth.autofillOTP"]
        scrollToElementIfNeeded(autofillOTPBtn, in: app, maxSwipes: 2)
        XCTAssertTrue(autofillOTPBtn.waitForExistence(timeout: 6), "Beta instant OTP autofill pill must appear")
        attachScreenshot(named: "07-Auth-PhoneOTP-Preview")
        autofillOTPBtn.tap()

        let verifyPhoneBtn = app.buttons["tarot.auth.verifyPhoneSignIn"]
        scrollToElementIfNeeded(verifyPhoneBtn, in: app, maxSwipes: 2)
        verifyPhoneBtn.tap()

        let rootTabBar = app.descendants(matching: .any)["tarot.floating.tabbar"].firstMatch
        XCTAssertTrue(rootTabBar.waitForExistence(timeout: 10), "Home tab bar must appear after Phone OTP sign-in")

        // 4. Open Personal Account Center & Sign Out back to Guest mode
        let accountPill = app.buttons["tarot.account.button"]
        XCTAssertTrue(accountPill.waitForExistence(timeout: 8), "Top account button must become accessible once Auth overlay closes")
        accountPill.tap()

        let accountCenter = app.descendants(matching: .any)["tarot.account.centerOverlay"].firstMatch
        XCTAssertTrue(accountCenter.waitForExistence(timeout: 6), "Account Center overlay must open for signed-in user")
        attachScreenshot(named: "08-AccountCenter-PhoneSignedIn")

        let signOutBtn = app.buttons["tarot.account.signOut"]
        scrollToElementIfNeeded(signOutBtn, in: app, maxSwipes: 3)
        XCTAssertTrue(signOutBtn.waitForExistence(timeout: 5))
        signOutBtn.tap()

        // 5. Perform a Daily Quick Draw in Explore (塔罗探索) as Guest, then Sign in with Apple and verify Guest reading merges automatically
        let exploreTabForDaily = app.buttons["tarot.tab.playground"]
        XCTAssertTrue(exploreTabForDaily.waitForExistence(timeout: 6), "Explore tab must be accessible after sign-out")
        exploreTabForDaily.tap()

        let dailyDrawBtn = app.buttons["tarot.daily.quickdraw"]
        scrollToElementIfNeeded(dailyDrawBtn, in: app, maxSwipes: 4)
        XCTAssertTrue(dailyDrawBtn.waitForExistence(timeout: 6))
        dailyDrawBtn.tap()

        let closeRitualBtn = app.buttons["tarot.ritual.close"]
        XCTAssertTrue(closeRitualBtn.waitForExistence(timeout: 8))
        closeRitualBtn.tap()

        XCTAssertTrue(accountPill.waitForExistence(timeout: 6))
        accountPill.tap()

        let agreementBtn = app.buttons["tarot.auth.agreementToggle"]
        XCTAssertTrue(agreementBtn.waitForExistence(timeout: 6))
        if (agreementBtn.value as? String) != "1" {
            agreementBtn.tap()
        }

        let appleSignInBtn = app.buttons["tarot.auth.appleSignIn"]
        XCTAssertTrue(appleSignInBtn.waitForExistence(timeout: 5))
        appleSignInBtn.tap()

        let journalTab = app.buttons["tarot.tab.journal"]
        XCTAssertTrue(journalTab.waitForExistence(timeout: 8), "Sign in with Apple must return cleanly to main tabs")
        journalTab.tap()
        XCTAssertFalse(
            app.descendants(matching: .any)["tarot.journal.empty"].firstMatch.exists,
            "Guest reading must automatically merge into newly signed-in Apple account"
        )

        // 6. Verify Guideline 5.1.1(v) two-step permanent Account Deletion purges account readings
        accountPill.tap()
        let deleteReqBtn = app.buttons["tarot.account.deleteRequest"]
        scrollToElementIfNeeded(deleteReqBtn, in: app, maxSwipes: 4)
        XCTAssertTrue(deleteReqBtn.waitForExistence(timeout: 5))
        deleteReqBtn.tap()

        let confirmDeleteBtn = app.buttons["tarot.account.confirmDelete"]
        scrollToElementIfNeeded(confirmDeleteBtn, in: app, maxSwipes: 3)
        XCTAssertTrue(confirmDeleteBtn.waitForExistence(timeout: 5), "Two-step permanent delete confirmation button must appear")
        confirmDeleteBtn.tap()

        XCTAssertTrue(
            app.descendants(matching: .any)["tarot.journal.empty"].firstMatch.waitForExistence(timeout: 6),
            "Permanent account deletion must purge all readings for the deleted account"
        )
    }
}

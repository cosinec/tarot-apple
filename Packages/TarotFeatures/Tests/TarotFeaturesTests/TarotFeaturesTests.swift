import Foundation
import SwiftUI
import Testing
#if canImport(AppKit)
import AppKit
#endif
#if canImport(CoreGraphics) && canImport(ImageIO) && canImport(UniformTypeIdentifiers)
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
#endif
@testable import TarotCore
@testable import TarotDesignSystem
@testable import TarotFeatures
@testable import TarotKit

@Suite("TarotFeatures Store, 4-Stage Ritual & Dormant Capabilities")
struct TarotFeaturesTests {
    @MainActor
    @Test("Default store hides AI and Membership UI while activating cleanly when flags & services flip on")
    func dormantCapabilitiesInvisibilityAndActivation() {
        let suiteName = "io.cosine.tarot.featurestests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let defaultStore = TarotAppStore(userDefaults: defaults, featureFlags: .default)
        #expect(defaultStore.shouldShowAIConsultationEntry == false)
        #expect(defaultStore.shouldShowMembershipUI == false)
        #expect(defaultStore.deck.count == 78)
        #expect(defaultStore.spreads.count == 7)

        // Simulate future release flipping flags on with mock active AI service
        struct MockActiveAIService: TarotAIConsultationService {
            var isAvailable: Bool { true }
            func streamConsultation(_ request: AIConsultationRequest) -> AsyncThrowingStream<AIConsultationChunk, any Error> {
                AsyncThrowingStream { continuation in
                    continuation.yield(AIConsultationChunk(delta: "Starlight insight", isFinal: true))
                    continuation.finish()
                }
            }
        }

        let futureFlags = TarotFeatureFlags(enableAIChat: true, enableMembership: true)
        let futureEntitlements = DefaultEntitlementService(
            isMembershipSystemEnabled: true,
            isAIChatEnabled: true,
            currentTier: .aetherBespoke
        )
        let activatedStore = TarotAppStore(
            userDefaults: defaults,
            featureFlags: futureFlags,
            aiService: MockActiveAIService(),
            entitlementService: futureEntitlements
        )
        #expect(activatedStore.shouldShowAIConsultationEntry == true)
        #expect(activatedStore.shouldShowMembershipUI == true)
    }

    @MainActor
    @Test("Full 4-stage ritual advances through shuffle, cut, fan draw, 3D reveal, journal persistence & collection unlock")
    func endToEndFourStageRitualAndTrilingualSwitch() {
        let suiteName = "io.cosine.tarot.ritualtests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = TarotAppStore(
            userDefaults: defaults,
            featureFlags: .default,
            randomSource: SeededSplitMix64RandomSource(seed: 2026)
        )

        store.setLocale(.zhTW)
        #expect(store.locale == .zhTW)

        store.startRitual(
            spread: TarotSpreadsRegistry.threeTimeSpread,
            topic: .love,
            prefilledQuestion: "我們接下來的關係走向？"
        )
        #expect(store.activeRitual?.stage == .intention)

        store.advanceToShuffleStage()
        #expect(store.activeRitual?.stage == .shuffleCut)
        store.performRitualShuffle()
        store.updateCutRatio(0.38)

        store.advanceToFanDraw()
        #expect(store.activeRitual?.stage == .fanDraw)
        store.selectCardFromFan(deckIndex: 7)
        #expect(store.activeRitual?.remainingCardsToDraw == 2)

        store.quickDrawRemainingCards()
        #expect(store.activeRitual?.stage == .revelation)
        #expect(store.activeRitual?.drawnCards.count == 3)
        #expect(store.activeRitual?.synthesis != nil)

        store.revealAllCards()
        #expect(store.activeRitual?.allCardsRevealed == true)
        #expect(store.readings.count == 1)
        #expect(store.collection.unlockedByCardId.count == 3)
        #expect(store.collection.dailyStreak == 1)

        // Quiz flow
        let correctIdx = store.currentQuiz.correctOptionIndex
        store.answerQuiz(optionIndex: correctIdx)
        #expect(store.quizProgress.totalCorrect == 1)
        store.nextQuizQuestion()
        #expect(store.selectedQuizOptionIndex == nil)
    }

    @MainActor
    @Test("Question-First Home Console updates topics, presets, smart depth plans, and completes Guided Card Draw with direct answers")
    func questionFirstGuidedDivinationStoreFlow() throws {
        let suiteName = "io.cosine.tarot.questionguided.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = TarotAppStore(
            userDefaults: defaults,
            featureFlags: .default,
            randomSource: SeededSplitMix64RandomSource(seed: 8888)
        )
        store.setLocale(.zhCN)

        // Default topic is general; switching topics updates presets and spread ordering immediately
        #expect(store.homeSelectedTopic == .general)
        store.selectHomeTopic(.love)
        #expect(store.homeSelectedTopic == .love)
        #expect(store.homePresetQuestions.count == 4)
        #expect(store.homePresetQuestions.allSatisfy { $0.topic == .love })
        #expect(store.homeOrderedSpreads.first?.id == .loveVenus)

        // Selecting a preset populates question text and auto-translates on locale change
        let firstLovePreset = try #require(store.homePresetQuestions.first)
        store.selectHomePresetQuestion(firstLovePreset)
        #expect(store.homeQuestionText == firstLovePreset.question.zhCN)

        store.setLocale(.en)
        #expect(store.homeQuestionText == firstLovePreset.question.en)
        store.setLocale(.zhCN)
        #expect(store.homeQuestionText == firstLovePreset.question.zhCN)

        // Verify Question/Preset selection and Draw Card Count (1 / 3 / 5) are strictly decoupled:
        // switching recommended preset questions or topics must NEVER auto-change the user's selected card count.
        #expect(store.homeSelectedDepth == .storyThree)
        store.selectHomeDepth(.quickOne)
        for topic in ReadingTopic.allCases {
            store.selectHomeTopic(topic)
            #expect(store.homeSelectedDepth == .quickOne)
            #expect(store.homeSmartPlan.effectiveDepth == .quickOne)
            #expect(store.homeSmartPlan.spread.cardCount == 1)
            for preset in store.homePresetQuestions {
                store.selectHomePresetQuestion(preset)
                #expect(store.homeSelectedDepth == .quickOne)
                #expect(store.homeSmartPlan.effectiveDepth == .quickOne)
                #expect(store.homeSmartPlan.spread.cardCount == 1)
            }
        }

        // Switch to two-choice Crossroads topic, explicitly choose 5-card depth, and launch Guided Card Draw directly into fanDraw
        store.selectHomeTopic(.decision)
        #expect(store.homeQuestionText.isEmpty) // cleared previous topic's preset automatically
        #expect(store.homeSelectedDepth == .quickOne) // topic switch preserved user's 1-card selection
        store.homeQuestionText = "去新公司还是留在现在的团队更适合我？"
        #expect(store.homeSmartPlan.recommendedDepth == .deepFive)
        #expect(store.homeSmartPlan.effectiveDepth == .quickOne) // typing a binary question still preserves 1-card selection
        store.selectHomeDepth(.deepFive)
        #expect(store.homeSmartPlan.effectiveDepth == .deepFive)
        #expect(store.homeSmartPlan.spread.id == .twoPaths)

        store.startQuestionReading()
        let session = try #require(store.activeRitual)
        #expect(session.isGuidedQuestionFlow == true)
        #expect(session.stage == .fanDraw)
        #expect(session.spread.id == .twoPaths)
        #expect(session.shuffleCount == 2)

        // Inline reshuffle resets partial face-up gacha draws, bumps deckDealGeneration, and increments shuffleCount
        let initialDealGen = try #require(store.activeRitual?.deckDealGeneration)
        store.selectCardFromFan(deckIndex: 3)
        #expect(store.activeRitual?.selectedDeckIndices == [3])
        #expect(store.activeRitual?.drawnCards.count == 1)
        #expect(store.activeRitual?.drawnCards.first?.isRevealed == true)
        #expect(store.activeRitual?.lastFlippedPositionIndex == 0)

        store.reshuffleActiveFanDeck()
        #expect(store.activeRitual?.selectedDeckIndices.isEmpty == true)
        #expect(store.activeRitual?.drawnCards.isEmpty == true)
        #expect(store.activeRitual?.lastFlippedPositionIndex == nil)
        #expect(store.activeRitual?.shuffleCount == 3)
        #expect((store.activeRitual?.deckDealGeneration ?? 0) > initialDealGen)

        // Gacha 1-prompt-1-tap: picking 2 cards manually immediately flips & deposits them face-up, then quick-draw fills remaining 3
        store.selectCardFromFan(deckIndex: 5)
        #expect(store.activeRitual?.drawnCards.count == 1)
        #expect(store.activeRitual?.drawnCards[0].isRevealed == true)
        #expect(store.activeRitual?.lastFlippedPositionIndex == 0)

        store.selectCardFromFan(deckIndex: 18)
        #expect(store.activeRitual?.drawnCards.count == 2)
        #expect(store.activeRitual?.drawnCards[1].isRevealed == true)
        #expect(store.activeRitual?.lastFlippedPositionIndex == 1)

        store.quickDrawRemainingCards()

        #expect(store.activeRitual?.stage == .revelation)
        #expect(store.activeRitual?.drawnCards.count == 5)
        #expect(store.activeRitual?.allCardsRevealed == true)
        #expect(store.readings.count == 1)
        let answer = try #require(store.activeRitual?.synthesis?.questionAnswer)
        #expect(answer.displayQuestion.zhCN == "去新公司还是留在现在的团队更适合我？")
        #expect(answer.twoPathComparison != nil)
        #expect(answer.slotInsights.count == 5)

        // Calling revealAllCards after gacha auto-reveal remains idempotent (no duplicate journal record)
        store.revealAllCards()
        #expect(store.activeRitual?.allCardsRevealed == true)
        #expect(store.readings.count == 1)

        // Verify pure manual 1-by-1 gacha flip completes on final tap without quickDraw
        store.selectHomeTopic(.general)
        store.selectHomeDepth(.quickOne)
        store.homeQuestionText = "今天适合主动推进合作吗？"
        store.startQuestionReading()
        #expect(store.activeRitual?.spread.cardCount == 1)
        store.selectCardFromFan(deckIndex: 12)
        #expect(store.activeRitual?.stage == .revelation)
        #expect(store.activeRitual?.allCardsRevealed == true)
        #expect(store.readings.count == 2)

        // Verify deferred 3D flip-and-fly ceremony completion holds `.fanDraw` until `finishDeferredFanDrawIfReady()` fires,
        // and verifies `decision_1` populates dynamic `promptPlan` without "方案 A / 方案 B"
        store.selectHomeTopic(.decision)
        store.selectHomeDepth(.deepFive)
        let decision1 = try #require(
            store.homePresetQuestions.first(where: { $0.id == "decision_1" })
        )
        store.selectHomePresetQuestion(decision1)
        store.startQuestionReading()

        let activeSession = try #require(store.activeRitual)
        #expect(activeSession.promptPlan.isAIGenerated == false)
        #expect(activeSession.promptPlan.choiceALabel?.zhCN.contains("果断出手") == true)
        #expect(activeSession.promptPlan.choiceBLabel?.zhCN.contains("暂缓等待") == true)
        #expect(activeSession.promptPlan.slotPrompts.count == 5)
        #expect(activeSession.promptPlan.slotPrompts.allSatisfy { !$0.badgeLabel.zhCN.contains("方案 A") })

        for idx in [0, 5, 13, 27] {
            _ = store.selectCardFromFan(deckIndex: idx, deferCompletion: true)
        }
        #expect(store.activeRitual?.stage == .fanDraw)
        #expect(store.activeRitual?.isAwaitingFinalRevealTransition == false)

        // Final 5th card with `deferCompletion: true` stages the card in 问题组 & persists immediately while ceremony finishes
        let finalDrawn = store.selectCardFromFan(deckIndex: 41, deferCompletion: true)
        #expect(finalDrawn != nil)
        #expect(store.activeRitual?.drawnCards.count == 5)
        #expect(store.activeRitual?.stage == .fanDraw)
        #expect(store.activeRitual?.isAwaitingFinalRevealTransition == true)
        #expect(store.readings.count == 3)

        store.finishDeferredFanDrawIfReady()
        #expect(store.activeRitual?.stage == .revelation)
        #expect(store.activeRitual?.isAwaitingFinalRevealTransition == false)
        #expect(store.readings.count == 3)
        let decision1Answer = try #require(store.activeRitual?.synthesis?.questionAnswer)
        #expect(decision1Answer.twoPathComparison?.pathATitle.zhCN.contains("果断出手") == true)
        #expect(decision1Answer.twoPathComparison?.pathBTitle.zhCN.contains("暂缓等待") == true)
    }

    @MainActor
    @Test("Four Tarot deck editions persist across reloads and decode backward-compatibly from legacy preference payloads")
    func fourTarotDeckEditionsPersistenceAndBackwardCompatibility() throws {
        #expect(TarotDeckEdition.allCases.count == 4)

        // Legacy payload missing `deckEdition` and `fontScale` must decode cleanly to `.classicWaite` & `.standard`
        let legacyJSON = Data(#"{"locale":"zh-Hans","themePreset":"aetherAbyss","allowReversals":true,"enableHaptics":true}"#.utf8)
        let decodedLegacy = try JSONDecoder().decode(TarotUserPreferences.self, from: legacyJSON)
        #expect(decodedLegacy.deckEdition == .classicWaite)
        #expect(decodedLegacy.fontScale == .standard)

        let suiteName = "io.cosine.tarot.deckeditions.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = TarotAppStore(userDefaults: defaults, featureFlags: .default)
        #expect(store.preferences.deckEdition == .classicWaite)

        for edition in TarotDeckEdition.allCases {
            store.setDeckEdition(edition)
            #expect(store.preferences.deckEdition == edition)
            #expect(!edition.localizedName.zhCN.isEmpty)
            #expect(!edition.plainSummary.zhCN.isEmpty)
        }

        store.setDeckEdition(.thothAlchemy)
        let reloaded = TarotAppStore(userDefaults: defaults, featureFlags: .default)
        #expect(reloaded.preferences.deckEdition == .thothAlchemy)
    }

    @MainActor
    @Test("Apple & Phone OTP authentication, Guest-to-Account reading merge, nickname update & permanent account deletion")
    func appleAndPhoneAuthStoreFlowAndAccountLifecycle() async throws {
        let suiteName = "io.cosine.tarot.authstoreflow.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let vault = TarotSecureAccountVault(
            serviceIdentifier: "io.cosine.tarot.authstoreflow.\(UUID().uuidString)",
            userDefaults: defaults,
            preferKeychain: false
        )
        let authService = DefaultTarotAuthService(
            vault: vault,
            remoteBaseURL: nil,
            cooldownSeconds: 0,
            randomSource: SeededSplitMix64RandomSource(seed: 9191)
        )
        let store = TarotAppStore(
            userDefaults: defaults,
            featureFlags: .default,
            authService: authService,
            randomSource: SeededSplitMix64RandomSource(seed: 5151)
        )
        store.setLocale(.zhCN)

        // Fresh launch opens Welcome Auth Overlay
        #expect(store.isShowingAuthOverlay == true)
        #expect(store.isSignedIn == false)

        // Attempting OTP send before accepting Terms & Privacy shows localized reminder
        store.authPhoneRegion = .cnMainland
        store.authPhoneInput = "13912345678"
        await store.sendPhoneVerificationCode()
        #expect(store.authErrorBannerMessage != nil)
        #expect(store.authActiveChallenge == nil)

        // Accept Terms & Privacy, request OTP, autofill preview code, and verify sign-in
        store.toggleAuthAgreement()
        #expect(store.authHasAcceptedAgreement == true)
        await store.sendPhoneVerificationCode()
        #expect(store.authErrorBannerMessage == nil)
        #expect(store.authActiveChallenge?.previewCodeIfLocal?.count == 6)

        store.autofillBetaPreviewOTP()
        #expect(store.authOTPInput.count == 6)

        await store.verifyPhoneAndSignIn()
        #expect(store.isSignedIn == true)
        #expect(store.isShowingAuthOverlay == false)
        #expect(store.currentAccount?.provider == .phone)
        #expect(store.currentAccount?.maskedPhone == "+86 139****5678")

        // Update nickname in Account Center and sign out
        store.handleTopAccountPillTap()
        #expect(store.isShowingAccountCenterOverlay == true)
        store.accountNicknameDraft = "星穹旅人"
        store.saveAccountDisplayName()
        #expect(store.currentAccount?.displayName == "星穹旅人")

        store.signOutCurrentAccount()
        #expect(store.isSignedIn == false)
        #expect(store.isShowingAccountCenterOverlay == false)

        // Perform a reading as Guest, then Sign in with Apple and verify Guest reading merges automatically
        store.startDailyQuickDraw()
        store.dismissRitual()
        #expect(store.readings.count == 1)

        store.presentAuthOverlay()
        #expect(store.isShowingAuthOverlay == true)
        await store.completeSignInWithApple(
            credential: AppleSignInCredentialPayload(
                appleUserIdentifier: "001892.apple.test.7788",
                fullName: "Aether Seeker",
                email: "aether@privaterelay.appleid.com"
            )
        )
        #expect(store.isSignedIn == true)
        #expect(store.isShowingAuthOverlay == false)
        #expect(store.currentAccount?.provider == .apple)
        #expect(store.readings.count == 1)

        // Permanent account deletion purges account readings & credentials
        store.handleTopAccountPillTap()
        store.isShowingDeleteAccountConfirm = true
        store.deleteCurrentAccountPermanently()
        #expect(store.isSignedIn == false)
        #expect(store.readings.isEmpty)

        // Font scale selection updates live preferences and persists across store reloads
        #expect(store.preferences.fontScale == .standard)
        store.setFontScale(.large)
        #expect(store.preferences.fontScale == .large)

        // Home shortcut opens Classic Spreads inside Explore tab
        #expect(store.playgroundSection == .intuitionQuiz)
        store.openClassicSpreadsInPlayground()
        #expect(store.selectedTab == .playground)
        #expect(store.playgroundSection == .classicSpreads)

        let reloadedStore = TarotAppStore(
            userDefaults: defaults,
            featureFlags: .default,
            authService: authService,
            randomSource: SeededSplitMix64RandomSource(seed: 5152)
        )
        #expect(reloadedStore.preferences.fontScale == .large)
    }

    @MainActor
    @Test("Drawing all 5 cards individually with deferred ceremony transitions to revelation reliably including watchdog fail-safe")
    func fiveCardDeferredCeremonyAndWatchdogAutoTransitionNeverStalls() async throws {
        let suiteName = "io.cosine.tarot.fivecardwatchdog.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = TarotAppStore(
            userDefaults: defaults,
            featureFlags: .default,
            randomSource: SeededSplitMix64RandomSource(seed: 20261210)
        )
        store.setLocale(.zhCN)
        store.selectHomeTopic(.decision)
        store.selectHomeDepth(.deepFive)
        if let preset = store.homePresetQuestions.first(where: { $0.id == "decision_1" }) {
            store.selectHomePresetQuestion(preset)
        }
        #expect(store.homeSelectedDepth == .deepFive)

        // Case A: View ceremony calls `finishDeferredFanDrawIfReady()` upon 5th card landing
        store.startQuestionReading()
        #expect(store.activeRitual?.stage == .fanDraw)
        #expect(store.activeRitual?.spread.cardCount == 5)

        for idx in 0..<5 {
            let drawn = store.selectCardFromFan(deckIndex: idx, deferCompletion: true)
            #expect(drawn != nil)
        }
        #expect(store.activeRitual?.drawnCards.count == 5)
        #expect(store.activeRitual?.isAwaitingFinalRevealTransition == true)
        #expect(store.activeRitual?.stage == .fanDraw)

        store.finishDeferredFanDrawIfReady()
        #expect(store.activeRitual?.stage == .revelation)
        #expect(store.activeRitual?.isAwaitingFinalRevealTransition == false)
        #expect(store.activeRitual?.synthesis != nil)
        #expect(store.activeRitual?.savedReadingId != nil)
        #expect(store.readings.count == 1)

        // Case B: Watchdog fail-safe automatically advances to `.revelation` even if view task is interrupted
        store.dismissRitual()
        store.selectHomeTopic(.decision)
        store.startQuestionReading()
        #expect(store.activeRitual?.stage == .fanDraw)
        #expect(store.activeRitual?.spread.cardCount == 5)

        for idx in 10..<15 {
            _ = store.selectCardFromFan(deckIndex: idx, deferCompletion: true)
        }
        #expect(store.activeRitual?.isAwaitingFinalRevealTransition == true)
        #expect(store.activeRitual?.stage == .fanDraw)

        var elapsedMs = 0
        while store.activeRitual?.stage == .fanDraw && elapsedMs < 4000 {
            try await Task.sleep(for: .milliseconds(100))
            elapsedMs += 100
        }
        #expect(store.activeRitual?.stage == .revelation)
        #expect(store.activeRitual?.isAwaitingFinalRevealTransition == false)
        #expect(store.activeRitual?.synthesis != nil)
        #expect(store.activeRitual?.savedReadingId != nil)
        #expect(store.readings.count == 2)
    }

    #if canImport(CoreGraphics) && canImport(ImageIO) && canImport(UniformTypeIdentifiers)
    @MainActor
    private func renderViewSnapshot<V: View>(
        _ view: V,
        preferences: TarotUserPreferences,
        isSheetPresentation: Bool = false,
        width: CGFloat = 393,
        height: CGFloat = 1120,
        fileName: String,
        exportDir: URL?
    ) throws -> CGImage {
        let rootView = TarotThemeContainer(
            preferences: preferences,
            isSheetPresentation: isSheetPresentation
        ) {
            view
        }
        .frame(width: width, height: height)
        .environment(\.colorScheme, .dark)

        let cgImage: CGImage
        #if canImport(AppKit)
        if exportDir != nil {
            _ = NSApplication.shared
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: width, height: height),
                styleMask: [.borderless],
                backing: .buffered,
                defer: false
            )
            window.appearance = NSAppearance(named: .darkAqua)
            let hostingView = NSHostingView(rootView: rootView)
            hostingView.frame = NSRect(x: 0, y: 0, width: width, height: height)
            window.contentView = hostingView
            hostingView.layoutSubtreeIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.05))
            hostingView.layoutSubtreeIfNeeded()

            let rep = try #require(hostingView.bitmapImageRepForCachingDisplay(in: hostingView.bounds))
            hostingView.cacheDisplay(in: hostingView.bounds, to: rep)
            cgImage = try #require(rep.cgImage)
        } else {
            let renderer = ImageRenderer(content: rootView)
            renderer.scale = 2.0
            cgImage = try #require(renderer.cgImage)
        }
        #else
        let renderer = ImageRenderer(content: rootView)
        renderer.scale = 2.0
        cgImage = try #require(renderer.cgImage)
        #endif

        #expect(cgImage.width >= Int(width))
        #expect(cgImage.height >= Int(height))

        if let exportDir {
            try FileManager.default.createDirectory(at: exportDir, withIntermediateDirectories: true)
            let url = exportDir.appendingPathComponent(fileName)
            if let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) {
                CGImageDestinationAddImage(dest, cgImage, nil)
                CGImageDestinationFinalize(dest)
            }
        }
        return cgImage
    }

    @MainActor
    private func renderSnapshot(
        of store: TarotAppStore,
        width: CGFloat = 393,
        height: CGFloat = 1120,
        fileName: String,
        exportDir: URL?
    ) throws -> CGImage {
        try renderViewSnapshot(
            TarotRootView(store: store),
            preferences: store.preferences,
            width: width,
            height: height,
            fileName: fileName,
            exportDir: exportDir
        )
    }

    @MainActor
    @Test("All redesigned Question-First & Auth screens lay out and rasterize cleanly at iPhone 393pt viewport")
    func visualRasterAuditAcrossQuestionFirstScreens() async throws {
        let suiteName = "io.cosine.tarot.visualaudit.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let exportDir = ProcessInfo.processInfo.environment["TAROT_SNAPSHOT_OUT_DIR"]
            .map { URL(fileURLWithPath: $0, isDirectory: true) }

        let vault = TarotSecureAccountVault(
            serviceIdentifier: "io.cosine.tarot.visualaudit.\(UUID().uuidString)",
            userDefaults: defaults,
            preferKeychain: false
        )
        let authService = DefaultTarotAuthService(
            vault: vault,
            remoteBaseURL: nil,
            cooldownSeconds: 60,
            randomSource: SeededSplitMix64RandomSource(seed: 20261208)
        )
        let store = TarotAppStore(
            userDefaults: defaults,
            featureFlags: .default,
            authService: authService,
            randomSource: SeededSplitMix64RandomSource(seed: 20261208)
        )
        store.setLocale(.zhCN)

        // 0a. Welcome Auth Gate (Sign in with Apple + Phone OTP + Guest escape)
        _ = try renderSnapshot(of: store, height: 880, fileName: "00a_welcome_auth_gate.png", exportDir: exportDir)

        // 0b. Welcome Auth Gate after requesting 6-digit OTP (Beta instant OTP banner + Autofill)
        store.toggleAuthAgreement()
        store.authPhoneInput = "13800138899"
        await store.sendPhoneVerificationCode()
        store.autofillBetaPreviewOTP()
        _ = try renderSnapshot(of: store, height: 940, fileName: "00b_welcome_auth_otp_preview.png", exportDir: exportDir)

        // Sign in with verified phone OTP so top bar shows signed-in pill
        await store.verifyPhoneAndSignIn()

        // 1. Streamlined Sanctuary Home at real iPhone 393×852 viewport (General default + Career/Thoth matching real-device feedback)
        _ = try renderSnapshot(of: store, height: 852, fileName: "01_home_general.png", exportDir: exportDir)

        store.selectHomeTopic(.career)
        store.setDeckEdition(.thothAlchemy)
        if let careerPreset = store.homePresetQuestions.first {
            store.selectHomePresetQuestion(careerPreset)
        }
        _ = try renderSnapshot(of: store, height: 852, fileName: "01b_home_career_thoth_852.png", exportDir: exportDir)
        store.setDeckEdition(.classicWaite)

        // 2. Home Question Console after tapping Love topic + preset question
        store.selectHomeTopic(.love)
        if let lovePreset = store.homePresetQuestions.first {
            store.selectHomePresetQuestion(lovePreset)
        }
        _ = try renderSnapshot(of: store, height: 880, fileName: "02_home_love_preset.png", exportDir: exportDir)

        // 3. Home Question Console after tapping Crossroads two-choice topic + preset `decision_1` + independent 5-card selection (at real iPhone 852pt viewport)
        store.selectHomeTopic(.decision)
        if let decisionPreset1 = store.homePresetQuestions.first(where: { $0.id == "decision_1" }) {
            store.selectHomePresetQuestion(decisionPreset1)
        }
        #expect(store.homeSelectedDepth == .storyThree) // preset tap kept default 3-card selection untouched
        store.selectHomeDepth(.deepFive)
        _ = try renderSnapshot(of: store, height: 852, fileName: "03_home_crossroads.png", exportDir: exportDir)

        // 4. Dedicated Full-Screen 2D Omni-Directional Card-Drawing Sanctuary across all 4 Tarot Deck Editions
        store.startQuestionReading()
        _ = try renderSnapshot(
            of: store,
            height: 852,
            fileName: "04a_sanctuary_2d_fresh.png",
            exportDir: exportDir
        )
        store.selectCardFromFan(deckIndex: 0)
        store.selectCardFromFan(deckIndex: 27)
        for edition in TarotDeckEdition.allCases {
            store.setDeckEdition(edition)
            _ = try renderSnapshot(
                of: store,
                height: 852,
                fileName: "04_sanctuary_2d_\(edition.rawValue).png",
                exportDir: exportDir
            )
        }
        store.setDeckEdition(.classicWaite)

        // 5. Direct Plain-Spoken Answer Hero report (zero meta-headers + top face-up showcase strip)
        store.quickDrawRemainingCards()
        store.revealAllCards()
        _ = try renderSnapshot(of: store, height: 2450, fileName: "05_direct_answer_report.png", exportDir: exportDir)

        // 6. Question-First Reading Journal with relocated streak & lunar guidance strip
        store.dismissRitual()
        store.selectedTab = .journal
        _ = try renderSnapshot(of: store, height: 900, fileName: "06_question_journal.png", exportDir: exportDir)

        // 6b. Compendium with relocated 78-card illumination progress header
        store.selectedTab = .compendium
        _ = try renderSnapshot(of: store, height: 880, fileName: "06b_compendium_progress.png", exportDir: exportDir)

        // 6c. Explore tab showing relocated Classic Tarot Spreads
        store.openClassicSpreadsInPlayground()
        _ = try renderSnapshot(of: store, height: 960, fileName: "06c_explore_classic_spreads.png", exportDir: exportDir)

        // 7. Personal Account Center (Signed-in profile, constellation stats, nickname editor, Sign Out & Delete Account)
        store.handleTopAccountPillTap()
        _ = try renderSnapshot(of: store, height: 880, fileName: "07_account_center_signed_in.png", exportDir: exportDir)

        // 8. Personal Account Center with inline Guideline 5.1.1(v) Delete Account confirmation expanded
        store.isShowingDeleteAccountConfirm = true
        _ = try renderSnapshot(of: store, height: 960, fileName: "08_account_delete_confirm.png", exportDir: exportDir)

        // 9. Home Question Console rasterized across Compact, Large, and Extra Large font scale presets
        store.dismissAccountCenterOverlay()
        store.selectedTab = .sanctuary
        for scale in [TarotFontScale.compact, .large, .extraLarge] {
            store.setFontScale(scale)
            _ = try renderSnapshot(
                of: store,
                height: 1020,
                fileName: "09_home_font_\(scale.rawValue).png",
                exportDir: exportDir
            )
        }

        // 10. Lightweight Modal Sheet Settings View showing the 4-preset Font Size selector & 2x2 palette grid
        for scale in [TarotFontScale.standard, .large, .extraLarge] {
            store.setFontScale(scale)
            _ = try renderViewSnapshot(
                TarotSettingsView(store: store),
                preferences: store.preferences,
                isSheetPresentation: true,
                width: 393,
                height: 920,
                fileName: "10_settings_font_\(scale.rawValue).png",
                exportDir: exportDir
            )
        }
    }
    #endif
}

@Suite("Floating tab bar scrub & scroll chrome")
struct FloatingTabBarChromeTests {
    @Test("Scroll tracker shrinks on downward reading, reveals on reversal and ignores top-edge flapping")
    func scrollTrackerHysteresis() {
        var tracker = TabBarScrollTracker()
        #expect(tracker.state == .expanded)

        // Small travel near the top never compacts.
        tracker.step(to: 40)
        #expect(tracker.state == .expanded)

        // Past the enter threshold while moving down → compact.
        tracker.step(to: 90)
        #expect(tracker.state == .compact)
        tracker.step(to: 300)
        #expect(tracker.isCompact)

        // A jitter smaller than the direction threshold keeps it compact.
        tracker.step(to: 297)
        #expect(tracker.isCompact)

        // A real reversal reveals the bar again, measured from the turning point.
        tracker.step(to: 280)
        #expect(tracker.state == .revealed)

        // Going down again compacts.
        tracker.step(to: 320)
        #expect(tracker.state == .compact)

        // Back near the top (and iOS rubber-banding below zero) → expanded.
        tracker.step(to: 10)
        #expect(tracker.state == .expanded)
        tracker.step(to: -30)
        #expect(tracker.state == .expanded)

        // Restored mid-page starts compact.
        #expect(TabBarScrollTracker(offset: 500).isCompact)
    }

    @Test("Scrub geometry maps finger x to tabs and keeps the lens inside the bar")
    func scrubGeometry() {
        // 4 tabs, 6pt gaps, slot = (342 - 18) / 4 = 81.
        let geometry = TabBarScrubGeometry(barWidth: 342, count: 4, spacing: 6)
        #expect(geometry.slotWidth == 81)
        #expect(geometry.restingOffset(for: 0) == 0)
        #expect(geometry.restingOffset(for: 3) == 261)
        #expect(geometry.restingOffset(for: 9) == 261)

        #expect(geometry.index(forFingerX: -20) == 0)
        #expect(geometry.index(forFingerX: 40) == 0)
        #expect(geometry.index(forFingerX: 83) == 0)
        #expect(geometry.index(forFingerX: 85) == 1)
        #expect(geometry.index(forFingerX: 200) == 2)
        #expect(geometry.index(forFingerX: 999) == 3)

        #expect(geometry.trackingOffset(forFingerX: 0) == 0)
        #expect(geometry.trackingOffset(forFingerX: 171) == 130.5)
        #expect(geometry.trackingOffset(forFingerX: 400) == 261)

        let empty = TabBarScrubGeometry(barWidth: 0, count: 0, spacing: 6)
        #expect(empty.index(forFingerX: 50) == 0)
        #expect(empty.slotWidth == 0)
    }

    @MainActor
    @Test("Store compacts the tab bar on scroll and re-expands it on tab switch")
    func storeTabBarCompaction() {
        let suiteName = "io.cosine.tarot.tabbar.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = TarotAppStore(userDefaults: defaults, featureFlags: .default)
        #expect(store.isTabBarCompact == false)
        store.reportTabBarScroll(offset: 30)
        store.reportTabBarScroll(offset: 200)
        #expect(store.isTabBarCompact == true)

        store.selectedTab = .compendium
        #expect(store.isTabBarCompact == false)

        // Re-selecting the same tab keeps the current state.
        store.reportTabBarScroll(offset: 30)
        store.reportTabBarScroll(offset: 200)
        store.selectedTab = .compendium
        #expect(store.isTabBarCompact == true)
    }
}

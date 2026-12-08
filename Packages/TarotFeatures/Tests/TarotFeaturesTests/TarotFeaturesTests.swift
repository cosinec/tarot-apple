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

        // Switch to two-choice Crossroads topic and launch Guided Card Draw directly into fanDraw
        store.selectHomeTopic(.decision)
        #expect(store.homeQuestionText.isEmpty) // cleared previous topic's preset automatically
        store.homeQuestionText = "去新公司还是留在现在的团队更适合我？"
        #expect(store.homeSmartPlan.recommendedDepth == .deepFive)
        #expect(store.homeSmartPlan.spread.id == .twoPaths)

        store.startQuestionReading()
        let session = try #require(store.activeRitual)
        #expect(session.isGuidedQuestionFlow == true)
        #expect(session.stage == .fanDraw)
        #expect(session.spread.id == .twoPaths)
        #expect(session.shuffleCount == 2)

        // Inline reshuffle resets partial selection and increments shuffleCount
        store.selectCardFromFan(deckIndex: 3)
        #expect(store.activeRitual?.selectedDeckIndices == [3])
        store.reshuffleActiveFanDeck()
        #expect(store.activeRitual?.selectedDeckIndices.isEmpty == true)
        #expect(store.activeRitual?.shuffleCount == 3)

        // Pick 2 cards manually and quick-draw remaining 3
        store.selectCardFromFan(deckIndex: 5)
        store.selectCardFromFan(deckIndex: 18)
        store.quickDrawRemainingCards()

        #expect(store.activeRitual?.stage == .revelation)
        #expect(store.activeRitual?.drawnCards.count == 5)
        let answer = try #require(store.activeRitual?.synthesis?.questionAnswer)
        #expect(answer.displayQuestion.zhCN == "去新公司还是留在现在的团队更适合我？")
        #expect(answer.twoPathComparison != nil)
        #expect(answer.slotInsights.count == 5)

        store.revealAllCards()
        #expect(store.activeRitual?.allCardsRevealed == true)
        #expect(store.readings.count == 1)
    }

    #if canImport(CoreGraphics) && canImport(ImageIO) && canImport(UniformTypeIdentifiers)
    @MainActor
    private func renderSnapshot(
        of store: TarotAppStore,
        width: CGFloat = 393,
        height: CGFloat = 1120,
        fileName: String,
        exportDir: URL?
    ) throws -> CGImage {
        let rootView = TarotThemeContainer(preferences: store.preferences) {
            TarotRootView(store: store)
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
    @Test("All redesigned Question-First screens lay out and rasterize cleanly at iPhone 393pt viewport")
    func visualRasterAuditAcrossQuestionFirstScreens() throws {
        let suiteName = "io.cosine.tarot.visualaudit.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let exportDir = ProcessInfo.processInfo.environment["TAROT_SNAPSHOT_OUT_DIR"]
            .map { URL(fileURLWithPath: $0, isDirectory: true) }

        let store = TarotAppStore(
            userDefaults: defaults,
            featureFlags: .default,
            randomSource: SeededSplitMix64RandomSource(seed: 20261208)
        )
        store.setLocale(.zhCN)

        // 1. Home Question Console (default General topic)
        _ = try renderSnapshot(of: store, height: 1180, fileName: "01_home_general.png", exportDir: exportDir)

        // 2. Home Question Console after tapping Love topic + preset question
        store.selectHomeTopic(.love)
        if let lovePreset = store.homePresetQuestions.first {
            store.selectHomePresetQuestion(lovePreset)
        }
        _ = try renderSnapshot(of: store, height: 1180, fileName: "02_home_love_preset.png", exportDir: exportDir)

        // 3. Home Question Console after tapping Crossroads two-choice topic + custom question
        store.selectHomeTopic(.decision)
        store.homeQuestionText = "我该接受新公司的 Offer，还是留在现在的团队继续深耕？"
        _ = try renderSnapshot(of: store, height: 1180, fileName: "03_home_crossroads.png", exportDir: exportDir)

        // 4. Guided 78-card 3-row selection table
        store.startQuestionReading()
        store.selectCardFromFan(deckIndex: 2)
        store.selectCardFromFan(deckIndex: 29)
        _ = try renderSnapshot(of: store, height: 960, fileName: "04_guided_card_table.png", exportDir: exportDir)

        // 5. Direct Question-Answer Hero report with Two-Path A vs B comparison
        store.quickDrawRemainingCards()
        store.revealAllCards()
        _ = try renderSnapshot(of: store, height: 1850, fileName: "05_direct_answer_report.png", exportDir: exportDir)

        // 6. Question-First Reading Journal
        store.dismissRitual()
        store.selectedTab = .journal
        _ = try renderSnapshot(of: store, height: 900, fileName: "06_question_journal.png", exportDir: exportDir)
    }
    #endif
}

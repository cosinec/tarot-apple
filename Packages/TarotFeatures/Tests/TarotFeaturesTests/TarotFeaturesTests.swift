import Foundation
import Testing
@testable import TarotCore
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
}

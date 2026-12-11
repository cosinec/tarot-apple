import Foundation
import Observation
import TarotCore
import TarotKit
#if canImport(UIKit)
import UIKit
#endif

public enum TarotRootTab: String, CaseIterable, Identifiable, Sendable {
    case sanctuary
    case compendium
    case playground
    case journal

    public var id: String { rawValue }

    public var accessibilityId: String {
        "tarot.tab.\(rawValue)"
    }

    public var systemImage: String {
        switch self {
        case .sanctuary: return "sparkles"
        case .compendium: return "square.grid.2x2.fill"
        case .playground: return "moon.stars.fill"
        case .journal: return "book.closed.fill"
        }
    }

    public var title: LocalizedText {
        switch self {
        case .sanctuary: return TarotStrings.tabSanctuary
        case .compendium: return TarotStrings.tabCompendium
        case .playground: return TarotStrings.tabPlayground
        case .journal: return TarotStrings.tabJournal
        }
    }
}

public enum PlaygroundSection: String, CaseIterable, Identifiable, Sendable {
    case intuitionQuiz
    case classicSpreads
    case birthTarot

    public var id: String { rawValue }

    public var accessibilityId: String {
        "tarot.playground.section.\(rawValue)"
    }

    public var title: LocalizedText {
        switch self {
        case .intuitionQuiz: return TarotStrings.playgroundTabQuiz
        case .classicSpreads: return TarotStrings.playgroundTabSpreads
        case .birthTarot: return TarotStrings.playgroundTabBirth
        }
    }
}

public enum RitualStage: Int, CaseIterable, Sendable, Comparable {
    case intention = 0
    case shuffleCut = 1
    case fanDraw = 2
    case revelation = 3

    public static func < (lhs: RitualStage, rhs: RitualStage) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    public var title: LocalizedText {
        switch self {
        case .intention: return TarotStrings.stageIntention
        case .shuffleCut: return TarotStrings.stageShuffle
        case .fanDraw: return TarotStrings.stageFanDraw
        case .revelation: return TarotStrings.stageReveal
        }
    }
}

public struct ActiveRitualSession: Sendable, Equatable, Identifiable {
    public let id: String
    public var spread: TarotSpread
    public var topic: ReadingTopic
    public var question: String
    public var promptPlan: QuestionPromptPlan
    public var stage: RitualStage
    public var shuffleCount: Int
    public var cutRatio: Double
    public var shuffledDeck: [TarotCard]
    public var selectedDeckIndices: [Int]
    public var drawnCards: [DrawnCard]
    public var synthesis: SpreadSynthesis?
    public var focusedPositionIndex: Int?
    public var lastFlippedPositionIndex: Int?
    public var deckDealGeneration: Int
    public var savedReadingId: String?
    public var isGuidedQuestionFlow: Bool
    public var isAwaitingFinalRevealTransition: Bool

    public init(
        id: String = UUID().uuidString,
        spread: TarotSpread,
        topic: ReadingTopic = .general,
        question: String = "",
        promptPlan: QuestionPromptPlan? = nil,
        stage: RitualStage = .intention,
        shuffleCount: Int = 0,
        cutRatio: Double = 0.5,
        shuffledDeck: [TarotCard] = TarotDeckCatalog.allCards,
        selectedDeckIndices: [Int] = [],
        drawnCards: [DrawnCard] = [],
        synthesis: SpreadSynthesis? = nil,
        focusedPositionIndex: Int? = nil,
        lastFlippedPositionIndex: Int? = nil,
        deckDealGeneration: Int = 0,
        savedReadingId: String? = nil,
        isGuidedQuestionFlow: Bool = false,
        isAwaitingFinalRevealTransition: Bool = false
    ) {
        self.id = id
        self.spread = spread
        self.topic = topic
        self.question = question
        self.promptPlan = promptPlan ?? QuestionDivinationAdvisor.buildQuestionPromptPlan(
            question: question,
            topic: topic,
            spread: spread
        )
        self.stage = stage
        self.shuffleCount = shuffleCount
        self.cutRatio = cutRatio
        self.shuffledDeck = shuffledDeck
        self.selectedDeckIndices = selectedDeckIndices
        self.drawnCards = drawnCards
        self.synthesis = synthesis
        self.focusedPositionIndex = focusedPositionIndex
        self.lastFlippedPositionIndex = lastFlippedPositionIndex
        self.deckDealGeneration = deckDealGeneration
        self.savedReadingId = savedReadingId
        self.isGuidedQuestionFlow = isGuidedQuestionFlow
        self.isAwaitingFinalRevealTransition = isAwaitingFinalRevealTransition
    }

    public var allCardsRevealed: Bool {
        !drawnCards.isEmpty && drawnCards.allSatisfy(\.isRevealed)
    }

    public var remainingCardsToDraw: Int {
        max(0, spread.cardCount - selectedDeckIndices.count)
    }
}

/// Central `@MainActor @Observable` coordinator managing state, persistence, trilingual switching, and dormant capabilities.
@MainActor
@Observable
public final class TarotAppStore {
    public var selectedTab: TarotRootTab = .sanctuary {
        didSet {
            // Each tab opens at its own scroll position, so the bar starts in full again.
            if selectedTab != oldValue { resetTabBarScroll() }
        }
    }
    /// Whether the floating tab bar is shrunk because the current tab is being read downward.
    /// Only this flag is observed; the per-frame tracker below is ignored to avoid re-rendering on every scroll tick.
    public private(set) var isTabBarCompact: Bool = false
    @ObservationIgnored private var tabBarScrollTracker = TabBarScrollTracker()
    public var playgroundSection: PlaygroundSection = .intuitionQuiz
    public var isShowingSettingsSheet: Bool = false
    public var inspectedCard: TarotCard?

    public private(set) var preferences: TarotUserPreferences
    public let featureFlags: TarotFeatureFlags
    public let deck: [TarotCard]
    public let spreads: [TarotSpread]

    public private(set) var readings: [ReadingRecord]
    public private(set) var collection: CollectionSnapshot
    public private(set) var quizProgress: QuizProgressSnapshot
    public private(set) var currentQuiz: TarotQuizQuestion
    public private(set) var selectedQuizOptionIndex: Int?
    public var activeRitual: ActiveRitualSession?

    // Home Question-First Divination Console state (Question/Topic and Draw Card Count are two independent choices)
    public var homeSelectedTopic: ReadingTopic = .general
    public var homeQuestionText: String = ""
    public var homeSelectedDepth: ReadingDepthMode = .storyThree

    /// Backward-compatible read-only mirror of the user's explicit card-count choice.
    public var homePreferredDepth: ReadingDepthMode? {
        homeSelectedDepth
    }

    // Compendium filters
    public var compendiumSuitFilter: TarotSuit?
    public var compendiumSearchQuery: String = ""

    // Authentication & Account Center state (Sign in with Apple + Phone OTP)
    public let authService: any TarotAuthenticationServing
    public private(set) var currentAccount: TarotUserAccount?
    public var isShowingAuthOverlay: Bool
    public var isShowingAccountCenterOverlay: Bool = false
    public var authPhoneRegion: PhoneCountryDialCode = .cnMainland
    public var authPhoneInput: String = ""
    public var authOTPInput: String = ""
    public var authHasAcceptedAgreement: Bool = false
    public private(set) var authActiveChallenge: PhoneOTPChallengeResult?
    public private(set) var authResendCountdownSeconds: Int = 0
    public private(set) var authIsBusy: Bool = false
    public var authErrorBannerMessage: String?
    public var isShowingDeleteAccountConfirm: Bool = false
    public var accountNicknameDraft: String = ""

    // Dormant AI & Membership service ports
    public let aiService: any TarotAIConsultationService
    public let questionPromptService: any TarotQuestionPromptGenerating
    public let entitlementService: any EntitlementEvaluating

    private let persistence: TarotPersistenceStore
    private var rng: any TarotRandomSource
    private var otpCountdownTask: Task<Void, Never>?
    private var deferredRevealWatchdogTask: Task<Void, Never>?
    #if os(iOS)
    @ObservationIgnored private lazy var softHapticGenerator = UIImpactFeedbackGenerator(style: .soft)
    @ObservationIgnored private lazy var mediumHapticGenerator = UIImpactFeedbackGenerator(style: .medium)
    @ObservationIgnored private lazy var rigidHapticGenerator = UIImpactFeedbackGenerator(style: .rigid)
    @ObservationIgnored private lazy var notificationHapticGenerator = UINotificationFeedbackGenerator()
    #endif

    /// Feeds the visible tab's scroll offset into the HappyClaw-style hysteresis tracker.
    public func reportTabBarScroll(offset: CGFloat) {
        tabBarScrollTracker.step(to: offset)
        let compact = tabBarScrollTracker.isCompact
        if compact != isTabBarCompact { isTabBarCompact = compact }
    }

    public func resetTabBarScroll() {
        tabBarScrollTracker = TabBarScrollTracker()
        if isTabBarCompact { isTabBarCompact = false }
    }

    public func openClassicSpreadsInPlayground() {
        playgroundSection = .classicSpreads
        selectedTab = .playground
        triggerSoftHaptic()
    }

    public var locale: TarotLocale {
        preferences.locale
    }

    /// Strictly `false` under default flags so end-users have zero awareness of dormant AI chat.
    public var shouldShowAIConsultationEntry: Bool {
        featureFlags.enableAIChat
            && aiService.isAvailable
            && entitlementService.evaluate(.aiFollowUpChat) != .hidden
    }

    /// Strictly `false` under default flags so end-users have zero awareness of dormant Membership UI.
    public var shouldShowMembershipUI: Bool {
        featureFlags.enableMembership && entitlementService.isMembershipUIVisible
    }

    public var currentMoonPhase: MoonPhaseSnapshot {
        TarotAstrologyEngine.moonPhase(at: Date())
    }

    public var todayDailyReading: ReadingRecord? {
        let todayKey = TarotShuffleEngine.dayKey(for: Date())
        return readings.first { record in
            record.spreadId == .daily && TarotShuffleEngine.dayKey(for: record.createdAt) == todayKey
        }
    }

    public var filteredCompendiumCards: [TarotCard] {
        TarotDeckCatalog.filterCards(
            suit: compendiumSuitFilter,
            searchQuery: compendiumSearchQuery,
            locale: preferences.locale
        )
    }

    public var homePresetQuestions: [PresetQuestionTemplate] {
        QuestionDivinationAdvisor.presetQuestions(for: homeSelectedTopic)
    }

    public var homeSmartPlan: SmartReadingPlan {
        QuestionDivinationAdvisor.recommendReadingPlan(
            question: homeQuestionText,
            topic: homeSelectedTopic,
            preferredDepth: homeSelectedDepth
        )
    }

    public var homeOrderedSpreads: [TarotSpread] {
        QuestionDivinationAdvisor.recommendedSpreads(for: homeSelectedTopic)
    }

    public init(
        userDefaults: UserDefaults = .standard,
        featureFlags: TarotFeatureFlags = .fromBundle(),
        authService: (any TarotAuthenticationServing)? = nil,
        aiService: (any TarotAIConsultationService)? = nil,
        questionPromptService: (any TarotQuestionPromptGenerating)? = nil,
        entitlementService: (any EntitlementEvaluating)? = nil,
        randomSource: (any TarotRandomSource)? = nil
    ) {
        let store = TarotPersistenceStore(userDefaults: userDefaults)
        self.persistence = store
        self.featureFlags = featureFlags
        self.deck = TarotDeckCatalog.allCards
        self.spreads = TarotSpreadsRegistry.allSpreads
        self.preferences = store.loadPreferences()

        let resolvedAuth: any TarotAuthenticationServing = authService ?? DefaultTarotAuthService(
            vault: TarotSecureAccountVault(
                userDefaults: userDefaults,
                preferKeychain: userDefaults === UserDefaults.standard
            ),
            randomSource: randomSource
        )
        self.authService = resolvedAuth
        let initialAccount = resolvedAuth.currentAccount
        self.currentAccount = initialAccount
        self.accountNicknameDraft = initialAccount?.displayName ?? ""
        self.isShowingAuthOverlay = (initialAccount == nil && !store.hasHandledWelcomeAuthPrompt())

        let activeAccountId = initialAccount?.userId
        self.readings = store.loadReadings(accountId: activeAccountId)
        self.collection = store.loadCollection(accountId: activeAccountId)
        self.quizProgress = store.loadQuizProgress(accountId: activeAccountId)

        self.aiService = aiService ?? DormantNoOpAIService()
        self.questionPromptService = questionPromptService ?? DormantNoOpQuestionPromptService()
        self.entitlementService = entitlementService ?? DefaultEntitlementService(
            isMembershipSystemEnabled: featureFlags.enableMembership,
            isAIChatEnabled: featureFlags.enableAIChat,
            currentTier: .free
        )

        var initialRng = randomSource ?? SystemTarotRandomSource()
        self.currentQuiz = Self.makeNextQuestion(deck: TarotDeckCatalog.allCards, rng: &initialRng)
        self.rng = initialRng
    }

    public var isSignedIn: Bool {
        currentAccount != nil
    }

    private var activeAccountId: String? {
        currentAccount?.userId
    }

    private static func makeNextQuestion(
        deck: [TarotCard],
        rng: inout any TarotRandomSource
    ) -> TarotQuizQuestion {
        var adapter = AnyRandomSourceAdapter(wrapped: rng)
        let question = IntuitionQuizEngine.generateQuestion(deck: deck, using: &adapter)
        rng = adapter.wrapped
        return question
    }

    // MARK: - Preferences

    public func setLocale(_ newLocale: TarotLocale) {
        let oldLocale = preferences.locale
        guard oldLocale != newLocale else { return }

        // Translate selected preset question seamlessly if it came from a built-in template
        let trimmed = homeQuestionText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            for topic in ReadingTopic.allCases {
                if let matchedPreset = QuestionDivinationAdvisor.presetQuestions(for: topic)
                    .first(where: { $0.question.resolve(oldLocale) == trimmed })
                {
                    homeQuestionText = matchedPreset.question.resolve(newLocale)
                    break
                }
            }
        }

        if var session = activeRitual {
            let activeTrimmed = session.question.trimmingCharacters(in: .whitespacesAndNewlines)
            if !activeTrimmed.isEmpty {
                for topic in ReadingTopic.allCases {
                    if let matchedPreset = QuestionDivinationAdvisor.presetQuestions(for: topic)
                        .first(where: { $0.question.resolve(oldLocale) == activeTrimmed })
                    {
                        session.question = matchedPreset.question.resolve(newLocale)
                        break
                    }
                }
            }
            session.promptPlan = QuestionDivinationAdvisor.buildQuestionPromptPlan(
                question: session.question,
                topic: session.topic,
                spread: session.spread
            )
            activeRitual = session
        }

        preferences.locale = newLocale
        persistence.savePreferences(preferences)
        triggerSoftHaptic()
    }

    public func setThemePreset(_ preset: CelestialThemePreset) {
        preferences.themePreset = preset
        persistence.savePreferences(preferences)
        triggerSoftHaptic()
    }

    public func setDeckEdition(_ edition: TarotDeckEdition) {
        guard preferences.deckEdition != edition else { return }
        preferences.deckEdition = edition
        persistence.savePreferences(preferences)
        triggerSoftHaptic()
    }

    public func setFontScale(_ scale: TarotFontScale) {
        guard preferences.fontScale != scale else { return }
        preferences.fontScale = scale
        persistence.savePreferences(preferences)
        triggerSoftHaptic()
    }

    public func setAllowReversals(_ enabled: Bool) {
        preferences.allowReversals = enabled
        persistence.savePreferences(preferences)
    }

    public func setEnableHaptics(_ enabled: Bool) {
        preferences.enableHaptics = enabled
        persistence.savePreferences(preferences)
    }

    public func setSavedBirthDate(_ date: Date) {
        preferences.savedBirthDate = date
        persistence.savePreferences(preferences)
    }

    // MARK: - Question-First Home Divination & 4-Stage Classic Ritual

    public func selectHomeTopic(_ topic: ReadingTopic) {
        let previousTopic = homeSelectedTopic
        homeSelectedTopic = topic

        // If the input box currently holds a preset question from the previous topic, clear it so new presets shine.
        // Never mutate `homeSelectedDepth` — question/topic and card count (1 / 3 / 5) are independent user choices.
        let trimmed = homeQuestionText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            let wasPreviousPreset = QuestionDivinationAdvisor.presetQuestions(for: previousTopic).contains { preset in
                TarotLocale.allCases.contains { preset.question.resolve($0) == trimmed }
            }
            if wasPreviousPreset && previousTopic != topic {
                homeQuestionText = ""
            }
        }
        triggerSoftHaptic()
    }

    public func selectHomePresetQuestion(_ preset: PresetQuestionTemplate) {
        homeSelectedTopic = preset.topic
        homeQuestionText = preset.question.resolve(locale)
        triggerSoftHaptic()
    }

    public func selectHomeDepth(_ depth: ReadingDepthMode) {
        homeSelectedDepth = depth
        triggerSoftHaptic()
    }

    /// Launches a streamlined zero-jargon Guided Card Draw directly from the user's question and topic.
    public func startQuestionReading() {
        cancelDeferredRevealWatchdog()
        let plan = homeSmartPlan
        var adapter = AnyRandomSourceAdapter(wrapped: rng)
        let firstPass = TarotShuffleEngine.shuffle(deck, using: &adapter)
        let secondPass = TarotShuffleEngine.shuffle(firstPass, using: &adapter)
        let cutRatio = Double(24 + (adapter.nextUInt64() % 31)) / 78.0
        let readyDeck = TarotShuffleEngine.cut(secondPass, ratio: cutRatio)
        rng = adapter.wrapped

        activeRitual = ActiveRitualSession(
            spread: plan.spread,
            topic: homeSelectedTopic,
            question: homeQuestionText.trimmingCharacters(in: .whitespacesAndNewlines),
            stage: .fanDraw,
            shuffleCount: 2,
            cutRatio: cutRatio,
            shuffledDeck: readyDeck,
            deckDealGeneration: 1,
            isGuidedQuestionFlow: true
        )
        triggerDeckUnfurlHaptic()
    }

    /// Reshuffles the active deck directly inside the Card Selection Table and resets any partially flipped tray slots.
    public func reshuffleActiveFanDeck() {
        cancelDeferredRevealWatchdog()
        guard var session = activeRitual, session.stage == .fanDraw else { return }
        var adapter = AnyRandomSourceAdapter(wrapped: rng)
        let shuffled = TarotShuffleEngine.shuffle(session.shuffledDeck, using: &adapter)
        let cutRatio = Double(20 + (adapter.nextUInt64() % 39)) / 78.0
        session.shuffledDeck = TarotShuffleEngine.cut(shuffled, ratio: cutRatio)
        session.cutRatio = cutRatio
        session.shuffleCount += 1
        session.selectedDeckIndices = []
        session.drawnCards = []
        session.synthesis = nil
        session.lastFlippedPositionIndex = nil
        session.focusedPositionIndex = nil
        session.isAwaitingFinalRevealTransition = false
        session.deckDealGeneration += 1
        rng = adapter.wrapped
        activeRitual = session
        triggerDeckUnfurlHaptic()
    }

    public func startRitual(
        spread: TarotSpread,
        topic: ReadingTopic = .general,
        prefilledQuestion: String = ""
    ) {
        cancelDeferredRevealWatchdog()
        var adapter = AnyRandomSourceAdapter(wrapped: rng)
        let preShuffled = TarotShuffleEngine.shuffle(deck, using: &adapter)
        rng = adapter.wrapped

        activeRitual = ActiveRitualSession(
            spread: spread,
            topic: topic,
            question: prefilledQuestion,
            stage: .intention,
            shuffleCount: 1,
            cutRatio: 0.5,
            shuffledDeck: preShuffled,
            isGuidedQuestionFlow: false
        )
        triggerSoftHaptic()
    }

    /// Launches a quick Daily Oracle ritual seeded or shuffled for instant morning clarity.
    public func startDailyQuickDraw() {
        if let existing = todayDailyReading,
           let firstDrawn = existing.drawnCards.first,
           let card = TarotDeckCatalog.card(id: firstDrawn.cardId)
        {
            inspectedCard = card
            return
        }

        let daily = TarotSpreadsRegistry.dailySpread
        let dailyQuestion = LocalizedText(
            zhCN: "今天我最需要留意的核心提醒与好运方向是什么？",
            zhTW: "今天我最需要留意的核心提醒與好運方向是什麼？",
            en: "What is today's most important reminder and favorable focus for me?"
        ).resolve(locale)

        var seeded = SeededSplitMix64RandomSource(seed: TarotShuffleEngine.dailySeed(for: Date()) ^ rng.nextUInt64())
        let shuffled = TarotShuffleEngine.shuffle(deck, using: &seeded)
        var drawn = TarotShuffleEngine.draw(
            from: shuffled,
            selectedDeckIndices: [0],
            allowReversals: preferences.allowReversals,
            using: &seeded
        )
        for idx in drawn.indices {
            drawn[idx].isRevealed = true
        }
        let synthesis = SpreadSynthesisEngine.synthesize(
            spread: daily,
            topic: .general,
            drawnCards: drawn,
            question: dailyQuestion
        )
        activeRitual = ActiveRitualSession(
            spread: daily,
            topic: .general,
            question: dailyQuestion,
            stage: .revelation,
            shuffleCount: 3,
            cutRatio: 0.5,
            shuffledDeck: shuffled,
            selectedDeckIndices: [0],
            drawnCards: drawn,
            synthesis: synthesis,
            focusedPositionIndex: 0,
            isGuidedQuestionFlow: true
        )
        _ = saveActiveRitualToJournal()
        triggerMediumHaptic()
    }

    public func updateRitualTopic(_ topic: ReadingTopic) {
        guard var session = activeRitual else { return }
        session.topic = topic
        session.promptPlan = QuestionDivinationAdvisor.buildQuestionPromptPlan(
            question: session.question,
            topic: session.topic,
            spread: session.spread
        )
        activeRitual = session
    }

    public func updateRitualQuestion(_ text: String) {
        guard var session = activeRitual else { return }
        session.question = text
        session.promptPlan = QuestionDivinationAdvisor.buildQuestionPromptPlan(
            question: session.question,
            topic: session.topic,
            spread: session.spread
        )
        activeRitual = session
    }

    public func advanceToShuffleStage() {
        guard var session = activeRitual else { return }
        session.stage = .shuffleCut
        activeRitual = session
        performRitualShuffle()
    }

    public func performRitualShuffle() {
        guard var session = activeRitual else { return }
        var adapter = AnyRandomSourceAdapter(wrapped: rng)
        session.shuffledDeck = TarotShuffleEngine.shuffle(session.shuffledDeck, using: &adapter)
        rng = adapter.wrapped
        session.shuffleCount += 1
        activeRitual = session
        triggerMediumHaptic()
    }

    public func updateCutRatio(_ ratio: Double) {
        guard var session = activeRitual else { return }
        session.cutRatio = min(0.88, max(0.12, ratio))
        activeRitual = session
    }

    public func advanceToFanDraw() {
        cancelDeferredRevealWatchdog()
        guard var session = activeRitual else { return }
        session.shuffledDeck = TarotShuffleEngine.cut(session.shuffledDeck, ratio: session.cutRatio)
        session.selectedDeckIndices = []
        session.drawnCards = []
        session.synthesis = nil
        session.lastFlippedPositionIndex = nil
        session.focusedPositionIndex = nil
        session.isAwaitingFinalRevealTransition = false
        session.promptPlan = QuestionDivinationAdvisor.buildQuestionPromptPlan(
            question: session.question,
            topic: session.topic,
            spread: session.spread
        )
        session.deckDealGeneration += 1
        session.stage = .fanDraw
        activeRitual = session
        triggerDeckUnfurlHaptic()
    }

    private func cancelDeferredRevealWatchdog() {
        deferredRevealWatchdogTask?.cancel()
        deferredRevealWatchdogTask = nil
    }

    private func scheduleDeferredRevealWatchdog(expectedSessionId: String, delayMilliseconds: Int = 1850) {
        cancelDeferredRevealWatchdog()
        deferredRevealWatchdogTask = Task.detached { [weak self] in
            try? await Task.sleep(for: .milliseconds(delayMilliseconds))
            guard !Task.isCancelled, let self else { return }
            await self.fireDeferredRevealWatchdogIfNeeded(expectedSessionId: expectedSessionId)
        }
    }

    private func fireDeferredRevealWatchdogIfNeeded(expectedSessionId: String) {
        guard let session = activeRitual,
              session.id == expectedSessionId,
              session.stage == .fanDraw,
              session.isAwaitingFinalRevealTransition || session.drawnCards.count >= session.spread.cardCount
        else { return }
        finishDeferredFanDrawIfReady()
    }

    /// Gacha-style 1-prompt-1-tap draw: tapping a card flips it face-up (`isRevealed = true`)
    /// into its Question-Group slot, fires crisp flip + deposit haptics, and advances to the next prompt.
    /// When `deferCompletion` is `true`, the final card holds `.fanDraw` briefly (`isAwaitingFinalRevealTransition = true`)
    /// so the Center-Stage 3D perspective flip and flight into the Question-Group dock play in full before `.revelation`.
    @discardableResult
    public func selectCardFromFan(deckIndex: Int, deferCompletion: Bool = false) -> DrawnCard? {
        guard var session = activeRitual, session.stage == .fanDraw else { return nil }
        guard !session.isAwaitingFinalRevealTransition else { return nil }
        let deckCount = max(1, session.shuffledDeck.count)
        let normalizedIndex = ((deckIndex % deckCount) + deckCount) % deckCount
        guard !session.selectedDeckIndices.contains(normalizedIndex) else { return nil }
        let slotIndex = session.drawnCards.count
        guard slotIndex < session.spread.cardCount else { return nil }

        var adapter = AnyRandomSourceAdapter(wrapped: rng)
        let singleDraw = TarotShuffleEngine.draw(
            from: session.shuffledDeck,
            selectedDeckIndices: [normalizedIndex],
            allowReversals: preferences.allowReversals,
            using: &adapter
        )
        rng = adapter.wrapped
        guard let rawCard = singleDraw.first else { return nil }

        let revealedCard = DrawnCard(
            positionIndex: slotIndex,
            cardId: rawCard.cardId,
            orientation: rawCard.orientation,
            isRevealed: true,
            drawnAt: rawCard.drawnAt
        )
        session.selectedDeckIndices.append(normalizedIndex)
        session.drawnCards.append(revealedCard)
        session.lastFlippedPositionIndex = slotIndex
        session.focusedPositionIndex = slotIndex

        if session.drawnCards.count == session.spread.cardCount {
            if deferCompletion {
                session.synthesis = SpreadSynthesisEngine.synthesize(
                    spread: session.spread,
                    topic: session.topic,
                    drawnCards: session.drawnCards,
                    question: session.question
                )
                session.isAwaitingFinalRevealTransition = true
                activeRitual = session
                triggerCardFlipAndDepositHaptic()
                autoPersistIfAllRevealed()
                scheduleDeferredRevealWatchdog(expectedSessionId: session.id)
            } else {
                cancelDeferredRevealWatchdog()
                completeDrawnReading(for: &session)
                activeRitual = session
                triggerReadingCompleteHaptic()
                autoPersistIfAllRevealed()
            }
        } else {
            activeRitual = session
            triggerCardFlipAndDepositHaptic()
        }
        return revealedCard
    }

    /// Completes a deferred final card flip ceremony and transitions smoothly from `.fanDraw` to `.revelation`.
    public func finishDeferredFanDrawIfReady() {
        cancelDeferredRevealWatchdog()
        guard var session = activeRitual,
              session.stage == .fanDraw,
              session.isAwaitingFinalRevealTransition || session.drawnCards.count >= session.spread.cardCount
        else { return }

        session.isAwaitingFinalRevealTransition = false
        if session.synthesis == nil {
            completeDrawnReading(for: &session)
        } else {
            session.focusedPositionIndex = 0
            session.stage = .revelation
        }
        activeRitual = session
        triggerReadingCompleteHaptic()
        autoPersistIfAllRevealed()
    }

    public func quickDrawRemainingCards() {
        cancelDeferredRevealWatchdog()
        guard var session = activeRitual, session.stage == .fanDraw else { return }
        session.isAwaitingFinalRevealTransition = false
        let deckCount = max(1, session.shuffledDeck.count)
        var newIndices: [Int] = []
        while session.selectedDeckIndices.count + newIndices.count < session.spread.cardCount {
            let candidate = Int(rng.nextUInt64() % UInt64(deckCount))
            if !session.selectedDeckIndices.contains(candidate) && !newIndices.contains(candidate) {
                newIndices.append(candidate)
            }
        }

        if !newIndices.isEmpty {
            var adapter = AnyRandomSourceAdapter(wrapped: rng)
            let batchDrawn = TarotShuffleEngine.draw(
                from: session.shuffledDeck,
                selectedDeckIndices: newIndices,
                allowReversals: preferences.allowReversals,
                using: &adapter
            )
            rng = adapter.wrapped

            for (offset, rawCard) in batchDrawn.enumerated() {
                let slotIndex = session.drawnCards.count
                if offset < newIndices.count {
                    session.selectedDeckIndices.append(newIndices[offset])
                }
                session.drawnCards.append(
                    DrawnCard(
                        positionIndex: slotIndex,
                        cardId: rawCard.cardId,
                        orientation: rawCard.orientation,
                        isRevealed: true,
                        drawnAt: rawCard.drawnAt
                    )
                )
            }
            session.lastFlippedPositionIndex = max(0, session.drawnCards.count - 1)
        }

        completeDrawnReading(for: &session)
        activeRitual = session
        triggerReadingCompleteHaptic()
        autoPersistIfAllRevealed()
    }

    private func completeDrawnReading(for session: inout ActiveRitualSession) {
        session.isAwaitingFinalRevealTransition = false
        session.synthesis = SpreadSynthesisEngine.synthesize(
            spread: session.spread,
            topic: session.topic,
            drawnCards: session.drawnCards,
            question: session.question
        )
        session.focusedPositionIndex = 0
        session.stage = .revelation
    }

    public func revealCard(at positionIndex: Int) {
        guard var session = activeRitual else { return }
        guard let idx = session.drawnCards.firstIndex(where: { $0.positionIndex == positionIndex }) else { return }
        let wasRevealed = session.drawnCards[idx].isRevealed
        session.drawnCards[idx].isRevealed = true
        session.focusedPositionIndex = positionIndex
        activeRitual = session

        if !wasRevealed {
            triggerCardFlipAndDepositHaptic()
            autoPersistIfAllRevealed()
        } else {
            triggerSoftHaptic()
        }
    }

    public func revealAllCards() {
        guard var session = activeRitual else { return }
        for idx in session.drawnCards.indices {
            session.drawnCards[idx].isRevealed = true
        }
        if session.focusedPositionIndex == nil {
            session.focusedPositionIndex = 0
        }
        activeRitual = session
        triggerMediumHaptic()
        autoPersistIfAllRevealed()
    }

    private func autoPersistIfAllRevealed() {
        guard let session = activeRitual,
              session.allCardsRevealed,
              session.savedReadingId == nil
        else { return }
        _ = saveActiveRitualToJournal()
    }

    @discardableResult
    public func saveActiveRitualToJournal(
        note: String = "",
        mood: MoodTag? = nil
    ) -> ReadingRecord? {
        guard var session = activeRitual,
              let synthesis = session.synthesis
        else { return nil }

        if let existingId = session.savedReadingId,
           let rIdx = readings.firstIndex(where: { $0.id == existingId })
        {
            if !note.isEmpty { readings[rIdx].journalNote = note }
            if let mood { readings[rIdx].mood = mood }
            persistence.saveReadings(readings, accountId: activeAccountId)
            return readings[rIdx]
        }

        let record = ReadingRecord(
            spreadId: session.spread.id,
            topic: session.topic,
            question: session.question.trimmingCharacters(in: .whitespacesAndNewlines),
            drawnCards: session.drawnCards,
            synthesis: synthesis,
            journalNote: note,
            mood: mood
        )
        readings.insert(record, at: 0)
        persistence.saveReadings(readings, accountId: activeAccountId)

        TarotPersistenceStore.applyReading(record, to: &collection)
        persistence.saveCollection(collection, accountId: activeAccountId)

        session.savedReadingId = record.id
        activeRitual = session
        return record
    }

    public func dismissRitual() {
        cancelDeferredRevealWatchdog()
        activeRitual = nil
    }

    // MARK: - Journal Management

    public func updateJournalEntry(id: String, note: String, mood: MoodTag?) {
        guard let idx = readings.firstIndex(where: { $0.id == id }) else { return }
        readings[idx].journalNote = note
        readings[idx].mood = mood
        persistence.saveReadings(readings, accountId: activeAccountId)
        triggerSoftHaptic()
    }

    public func deleteReading(id: String) {
        readings.removeAll { $0.id == id }
        persistence.saveReadings(readings, accountId: activeAccountId)
    }

    // MARK: - Intuition Quiz

    public func answerQuiz(optionIndex: Int) {
        guard selectedQuizOptionIndex == nil else { return }
        guard (0..<currentQuiz.optionCardIds.count).contains(optionIndex) else { return }
        selectedQuizOptionIndex = optionIndex
        let isCorrect = optionIndex == currentQuiz.correctOptionIndex
        IntuitionQuizEngine.recordAnswer(isCorrect: isCorrect, into: &quizProgress)
        persistence.saveQuizProgress(quizProgress, accountId: activeAccountId)
        triggerSoftHaptic()
    }

    public func nextQuizQuestion() {
        selectedQuizOptionIndex = nil
        currentQuiz = Self.makeNextQuestion(deck: deck, rng: &rng)
    }

    // MARK: - Authentication & Account Center (Sign in with Apple + Phone OTP)

    public func handleTopAccountPillTap() {
        authErrorBannerMessage = nil
        if let currentAccount {
            accountNicknameDraft = currentAccount.displayName
            isShowingDeleteAccountConfirm = false
            isShowingAccountCenterOverlay = true
        } else {
            isShowingAuthOverlay = true
        }
        triggerSoftHaptic()
    }

    public func presentAuthOverlay() {
        authErrorBannerMessage = nil
        isShowingAccountCenterOverlay = false
        isShowingSettingsSheet = false
        isShowingAuthOverlay = true
        triggerSoftHaptic()
    }

    public func continueAsGuest() {
        authErrorBannerMessage = nil
        persistence.setHasHandledWelcomeAuthPrompt(true)
        isShowingAuthOverlay = false
        triggerSoftHaptic()
    }

    public func dismissAccountCenterOverlay() {
        isShowingDeleteAccountConfirm = false
        isShowingAccountCenterOverlay = false
    }

    public func toggleAuthAgreement() {
        authHasAcceptedAgreement.toggle()
        if authHasAcceptedAgreement {
            authErrorBannerMessage = nil
        }
        triggerSoftHaptic()
    }

    public func sendPhoneVerificationCode() async {
        authErrorBannerMessage = nil
        guard authHasAcceptedAgreement else {
            authErrorBannerMessage = TarotAuthError.agreementRequired.localizedMessage(for: locale)
            return
        }
        guard !authIsBusy else { return }

        authIsBusy = true
        defer { authIsBusy = false }

        do {
            let challenge = try await authService.sendPhoneOTP(
                region: authPhoneRegion,
                rawPhone: authPhoneInput
            )
            authActiveChallenge = challenge
            startOTPCountdown(seconds: challenge.cooldownSeconds)
            triggerSoftHaptic()
        } catch let authErr as TarotAuthError {
            authErrorBannerMessage = authErr.localizedMessage(for: locale)
        } catch {
            authErrorBannerMessage = TarotAuthError.remoteGatewayFailed(error.localizedDescription)
                .localizedMessage(for: locale)
        }
    }

    public func autofillBetaPreviewOTP() {
        guard let code = authActiveChallenge?.previewCodeIfLocal else { return }
        authOTPInput = code
        authErrorBannerMessage = nil
        triggerSoftHaptic()
    }

    public func verifyPhoneAndSignIn() async {
        authErrorBannerMessage = nil
        guard authHasAcceptedAgreement else {
            authErrorBannerMessage = TarotAuthError.agreementRequired.localizedMessage(for: locale)
            return
        }
        guard !authIsBusy else { return }

        authIsBusy = true
        defer { authIsBusy = false }

        do {
            let signedInAccount = try await authService.verifyPhoneOTP(
                region: authPhoneRegion,
                rawPhone: authPhoneInput,
                code: authOTPInput
            )
            activateSignedInAccount(signedInAccount)
        } catch let authErr as TarotAuthError {
            authErrorBannerMessage = authErr.localizedMessage(for: locale)
        } catch {
            authErrorBannerMessage = TarotAuthError.remoteGatewayFailed(error.localizedDescription)
                .localizedMessage(for: locale)
        }
    }

    public func ensureAgreementBeforeAppleSignIn() -> Bool {
        if !authHasAcceptedAgreement {
            authErrorBannerMessage = TarotAuthError.agreementRequired.localizedMessage(for: locale)
            return false
        }
        authErrorBannerMessage = nil
        return true
    }

    public func completeSignInWithApple(credential: AppleSignInCredentialPayload) async {
        authErrorBannerMessage = nil
        guard !authIsBusy else { return }

        authIsBusy = true
        defer { authIsBusy = false }

        do {
            let signedInAccount = try await authService.signInWithApple(credential: credential)
            activateSignedInAccount(signedInAccount)
        } catch let authErr as TarotAuthError {
            authErrorBannerMessage = authErr.localizedMessage(for: locale)
        } catch {
            authErrorBannerMessage = TarotAuthError.appleAuthorizationFailed(error.localizedDescription)
                .localizedMessage(for: locale)
        }
    }

    public func handleAppleSignInError(_ authError: TarotAuthError) {
        if case .appleAuthorizationCancelled = authError {
            // Silent or gentle notice without alarming error state when user taps Cancel on system Apple sheet
            authErrorBannerMessage = nil
            return
        }
        authErrorBannerMessage = authError.localizedMessage(for: locale)
    }

    private func activateSignedInAccount(_ account: TarotUserAccount) {
        otpCountdownTask?.cancel()
        otpCountdownTask = nil
        authResendCountdownSeconds = 0
        authActiveChallenge = nil
        authOTPInput = ""
        authErrorBannerMessage = nil

        persistence.setHasHandledWelcomeAuthPrompt(true)
        let merged = persistence.mergeGuestDataIntoAccount(accountId: account.userId)
        currentAccount = account
        accountNicknameDraft = account.displayName
        readings = merged.readings
        collection = merged.collection
        quizProgress = merged.quizProgress
        isShowingAuthOverlay = false
        triggerMediumHaptic()
    }

    public func saveAccountDisplayName() {
        guard let updated = try? authService.updateDisplayName(accountNicknameDraft) else { return }
        currentAccount = updated
        accountNicknameDraft = updated.displayName
        triggerSoftHaptic()
    }

    public func signOutCurrentAccount() {
        authService.signOut()
        currentAccount = nil
        accountNicknameDraft = ""
        isShowingDeleteAccountConfirm = false
        isShowingAccountCenterOverlay = false
        readings = persistence.loadReadings(accountId: nil)
        collection = persistence.loadCollection(accountId: nil)
        quizProgress = persistence.loadQuizProgress(accountId: nil)
        triggerSoftHaptic()
    }

    public func deleteCurrentAccountPermanently() {
        if let deletedUserId = authService.deleteCurrentAccount() {
            persistence.purgeAccountData(accountId: deletedUserId)
        }
        currentAccount = nil
        accountNicknameDraft = ""
        isShowingDeleteAccountConfirm = false
        isShowingAccountCenterOverlay = false
        readings = persistence.loadReadings(accountId: nil)
        collection = persistence.loadCollection(accountId: nil)
        quizProgress = persistence.loadQuizProgress(accountId: nil)
        triggerMediumHaptic()
    }

    private func startOTPCountdown(seconds: Int) {
        otpCountdownTask?.cancel()
        guard seconds > 0 else {
            authResendCountdownSeconds = 0
            return
        }
        authResendCountdownSeconds = seconds
        otpCountdownTask = Task { [weak self] in
            var remaining = seconds
            while remaining > 0 && !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, let self else { return }
                remaining -= 1
                self.authResendCountdownSeconds = max(0, remaining)
            }
        }
    }

    // MARK: - Haptics

    private func triggerSoftHaptic() {
        guard preferences.enableHaptics else { return }
        #if os(iOS)
        softHapticGenerator.impactOccurred()
        #endif
    }

    private func triggerMediumHaptic() {
        guard preferences.enableHaptics else { return }
        #if os(iOS)
        mediumHapticGenerator.impactOccurred()
        #endif
    }

    /// Multi-pulse tactile feedback when the 78-card spread unfurls onto the table or reshuffles.
    private func triggerDeckUnfurlHaptic() {
        guard preferences.enableHaptics else { return }
        #if os(iOS)
        softHapticGenerator.prepare()
        mediumHapticGenerator.prepare()
        softHapticGenerator.impactOccurred(intensity: 0.72)
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(90))
            guard let self, self.preferences.enableHaptics else { return }
            self.mediumHapticGenerator.impactOccurred(intensity: 0.90)
        }
        #endif
    }

    /// Crisp gacha-style card flip snap + velvet slot deposit pulse when tapping a card.
    private func triggerCardFlipAndDepositHaptic() {
        guard preferences.enableHaptics else { return }
        #if os(iOS)
        rigidHapticGenerator.prepare()
        softHapticGenerator.prepare()
        rigidHapticGenerator.impactOccurred(intensity: 0.95)
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(115))
            guard let self, self.preferences.enableHaptics else { return }
            self.softHapticGenerator.impactOccurred(intensity: 0.80)
        }
        #endif
    }

    /// Velvet slot-lock tactile pulse when a 3D-flipped card settles into the Question-Group dock.
    public func triggerCardLandInGroupHaptic() {
        guard preferences.enableHaptics else { return }
        #if os(iOS)
        mediumHapticGenerator.prepare()
        mediumHapticGenerator.impactOccurred(intensity: 0.85)
        #endif
    }

    /// Crisp flip + completion notification chime when the final slot is filled and the reading opens.
    private func triggerReadingCompleteHaptic() {
        guard preferences.enableHaptics else { return }
        #if os(iOS)
        rigidHapticGenerator.prepare()
        notificationHapticGenerator.prepare()
        rigidHapticGenerator.impactOccurred(intensity: 1.0)
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(130))
            guard let self, self.preferences.enableHaptics else { return }
            self.notificationHapticGenerator.notificationOccurred(.success)
        }
        #endif
    }
}

private struct AnyRandomSourceAdapter: TarotRandomSource {
    var wrapped: any TarotRandomSource

    mutating func nextUInt64() -> UInt64 {
        wrapped.nextUInt64()
    }
}

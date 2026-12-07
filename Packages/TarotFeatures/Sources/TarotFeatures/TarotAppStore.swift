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
    public var stage: RitualStage
    public var shuffleCount: Int
    public var cutRatio: Double
    public var shuffledDeck: [TarotCard]
    public var selectedDeckIndices: [Int]
    public var drawnCards: [DrawnCard]
    public var synthesis: SpreadSynthesis?
    public var focusedPositionIndex: Int?
    public var savedReadingId: String?

    public init(
        id: String = UUID().uuidString,
        spread: TarotSpread,
        topic: ReadingTopic = .general,
        question: String = "",
        stage: RitualStage = .intention,
        shuffleCount: Int = 0,
        cutRatio: Double = 0.5,
        shuffledDeck: [TarotCard] = TarotDeckCatalog.allCards,
        selectedDeckIndices: [Int] = [],
        drawnCards: [DrawnCard] = [],
        synthesis: SpreadSynthesis? = nil,
        focusedPositionIndex: Int? = nil,
        savedReadingId: String? = nil
    ) {
        self.id = id
        self.spread = spread
        self.topic = topic
        self.question = question
        self.stage = stage
        self.shuffleCount = shuffleCount
        self.cutRatio = cutRatio
        self.shuffledDeck = shuffledDeck
        self.selectedDeckIndices = selectedDeckIndices
        self.drawnCards = drawnCards
        self.synthesis = synthesis
        self.focusedPositionIndex = focusedPositionIndex
        self.savedReadingId = savedReadingId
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
    public var selectedTab: TarotRootTab = .sanctuary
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

    // Compendium filters
    public var compendiumSuitFilter: TarotSuit?
    public var compendiumSearchQuery: String = ""

    // Dormant AI & Membership service ports
    public let aiService: any TarotAIConsultationService
    public let entitlementService: any EntitlementEvaluating

    private let persistence: TarotPersistenceStore
    private var rng: any TarotRandomSource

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

    public init(
        userDefaults: UserDefaults = .standard,
        featureFlags: TarotFeatureFlags = .fromBundle(),
        aiService: (any TarotAIConsultationService)? = nil,
        entitlementService: (any EntitlementEvaluating)? = nil,
        randomSource: (any TarotRandomSource)? = nil
    ) {
        let store = TarotPersistenceStore(userDefaults: userDefaults)
        self.persistence = store
        self.featureFlags = featureFlags
        self.deck = TarotDeckCatalog.allCards
        self.spreads = TarotSpreadsRegistry.allSpreads
        self.preferences = store.loadPreferences()
        self.readings = store.loadReadings()
        self.collection = store.loadCollection()
        self.quizProgress = store.loadQuizProgress()

        self.aiService = aiService ?? DormantNoOpAIService()
        self.entitlementService = entitlementService ?? DefaultEntitlementService(
            isMembershipSystemEnabled: featureFlags.enableMembership,
            isAIChatEnabled: featureFlags.enableAIChat,
            currentTier: .free
        )

        var initialRng = randomSource ?? SystemTarotRandomSource()
        self.currentQuiz = Self.makeNextQuestion(deck: TarotDeckCatalog.allCards, rng: &initialRng)
        self.rng = initialRng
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
        guard preferences.locale != newLocale else { return }
        preferences.locale = newLocale
        persistence.savePreferences(preferences)
        triggerSoftHaptic()
    }

    public func setThemePreset(_ preset: CelestialThemePreset) {
        preferences.themePreset = preset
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

    // MARK: - 4-Stage Interactive Ritual

    public func startRitual(
        spread: TarotSpread,
        topic: ReadingTopic = .general,
        prefilledQuestion: String = ""
    ) {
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
            shuffledDeck: preShuffled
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
        var seeded = SeededSplitMix64RandomSource(seed: TarotShuffleEngine.dailySeed(for: Date()) ^ rng.nextUInt64())
        let shuffled = TarotShuffleEngine.shuffle(deck, using: &seeded)
        let drawn = TarotShuffleEngine.draw(
            from: shuffled,
            selectedDeckIndices: [0],
            allowReversals: preferences.allowReversals,
            using: &seeded
        )
        let synthesis = SpreadSynthesisEngine.synthesize(
            spread: daily,
            topic: .general,
            drawnCards: drawn
        )
        activeRitual = ActiveRitualSession(
            spread: daily,
            topic: .general,
            question: "",
            stage: .revelation,
            shuffleCount: 3,
            cutRatio: 0.5,
            shuffledDeck: shuffled,
            selectedDeckIndices: [0],
            drawnCards: drawn,
            synthesis: synthesis,
            focusedPositionIndex: 0
        )
        triggerMediumHaptic()
    }

    public func updateRitualTopic(_ topic: ReadingTopic) {
        guard var session = activeRitual else { return }
        session.topic = topic
        activeRitual = session
    }

    public func updateRitualQuestion(_ text: String) {
        guard var session = activeRitual else { return }
        session.question = text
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
        guard var session = activeRitual else { return }
        session.shuffledDeck = TarotShuffleEngine.cut(session.shuffledDeck, ratio: session.cutRatio)
        session.selectedDeckIndices = []
        session.drawnCards = []
        session.stage = .fanDraw
        activeRitual = session
        triggerMediumHaptic()
    }

    public func selectCardFromFan(deckIndex: Int) {
        guard var session = activeRitual, session.stage == .fanDraw else { return }
        guard !session.selectedDeckIndices.contains(deckIndex) else { return }
        guard session.selectedDeckIndices.count < session.spread.cardCount else { return }

        session.selectedDeckIndices.append(deckIndex)
        triggerSoftHaptic()

        if session.selectedDeckIndices.count == session.spread.cardCount {
            finalizeDraw(for: &session)
        }
        activeRitual = session
    }

    public func quickDrawRemainingCards() {
        guard var session = activeRitual, session.stage == .fanDraw else { return }
        while session.selectedDeckIndices.count < session.spread.cardCount {
            let candidate = Int(rng.nextUInt64() % UInt64(max(1, session.shuffledDeck.count)))
            if !session.selectedDeckIndices.contains(candidate) {
                session.selectedDeckIndices.append(candidate)
            }
        }
        finalizeDraw(for: &session)
        activeRitual = session
        triggerMediumHaptic()
    }

    private func finalizeDraw(for session: inout ActiveRitualSession) {
        var adapter = AnyRandomSourceAdapter(wrapped: rng)
        let drawn = TarotShuffleEngine.draw(
            from: session.shuffledDeck,
            selectedDeckIndices: session.selectedDeckIndices,
            allowReversals: preferences.allowReversals,
            using: &adapter
        )
        rng = adapter.wrapped
        session.drawnCards = drawn
        session.synthesis = SpreadSynthesisEngine.synthesize(
            spread: session.spread,
            topic: session.topic,
            drawnCards: drawn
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
            triggerSoftHaptic()
            autoPersistIfAllRevealed()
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
            persistence.saveReadings(readings)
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
        persistence.saveReadings(readings)

        TarotPersistenceStore.applyReading(record, to: &collection)
        persistence.saveCollection(collection)

        session.savedReadingId = record.id
        activeRitual = session
        return record
    }

    public func dismissRitual() {
        activeRitual = nil
    }

    // MARK: - Journal Management

    public func updateJournalEntry(id: String, note: String, mood: MoodTag?) {
        guard let idx = readings.firstIndex(where: { $0.id == id }) else { return }
        readings[idx].journalNote = note
        readings[idx].mood = mood
        persistence.saveReadings(readings)
        triggerSoftHaptic()
    }

    public func deleteReading(id: String) {
        readings.removeAll { $0.id == id }
        persistence.saveReadings(readings)
    }

    // MARK: - Intuition Quiz

    public func answerQuiz(optionIndex: Int) {
        guard selectedQuizOptionIndex == nil else { return }
        guard (0..<currentQuiz.optionCardIds.count).contains(optionIndex) else { return }
        selectedQuizOptionIndex = optionIndex
        let isCorrect = optionIndex == currentQuiz.correctOptionIndex
        IntuitionQuizEngine.recordAnswer(isCorrect: isCorrect, into: &quizProgress)
        persistence.saveQuizProgress(quizProgress)
        triggerSoftHaptic()
    }

    public func nextQuizQuestion() {
        selectedQuizOptionIndex = nil
        currentQuiz = Self.makeNextQuestion(deck: deck, rng: &rng)
    }

    // MARK: - Haptics

    private func triggerSoftHaptic() {
        guard preferences.enableHaptics else { return }
        #if os(iOS)
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.impactOccurred()
        #endif
    }

    private func triggerMediumHaptic() {
        guard preferences.enableHaptics else { return }
        #if os(iOS)
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        #endif
    }
}

private struct AnyRandomSourceAdapter: TarotRandomSource {
    var wrapped: any TarotRandomSource

    mutating func nextUInt64() -> UInt64 {
        wrapped.nextUInt64()
    }
}

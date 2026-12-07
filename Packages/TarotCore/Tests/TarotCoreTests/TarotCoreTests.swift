import Foundation
import Testing
@testable import TarotCore
@testable import TarotKit

@Suite("TarotCore 78-Card Trilingual Deck, Spreads & Synthesis")
struct TarotCoreTests {
    @Test("All 78 RWS cards exist with unique IDs and non-empty zh-CN, zh-TW, and en meanings")
    func full78CardCatalogIntegrity() {
        let deck = TarotDeckCatalog.allCards
        #expect(deck.count == 78)
        #expect(Set(deck.map(\.id)).count == 78)

        let majors = deck.filter { $0.arcana == .major }
        let wands = deck.filter { $0.suit == .wands }
        let cups = deck.filter { $0.suit == .cups }
        let swords = deck.filter { $0.suit == .swords }
        let pentacles = deck.filter { $0.suit == .pentacles }

        #expect(majors.count == 22)
        #expect(wands.count == 14)
        #expect(cups.count == 14)
        #expect(swords.count == 14)
        #expect(pentacles.count == 14)

        for card in deck {
            for locale in TarotLocale.allCases {
                #expect(!card.name.resolve(locale).isEmpty)
                #expect(card.uprightKeywords.resolve(locale).count >= 3)
                #expect(card.reversedKeywords.resolve(locale).count >= 3)
                #expect(!card.uprightMeaning.summary.resolve(locale).isEmpty)
                #expect(!card.uprightMeaning.love.resolve(locale).isEmpty)
                #expect(!card.uprightMeaning.career.resolve(locale).isEmpty)
                #expect(!card.uprightMeaning.wealth.resolve(locale).isEmpty)
                #expect(!card.uprightMeaning.advice.resolve(locale).isEmpty)
                #expect(!card.reversedMeaning.summary.resolve(locale).isEmpty)
                #expect(!card.affirmation.resolve(locale).isEmpty)
            }
        }
    }

    @Test("All 7 spreads define matching position counts and normalized spatial coordinates")
    func sevenSpreadsIntegrity() {
        let spreads = TarotSpreadsRegistry.allSpreads
        #expect(spreads.count == 7)

        for spread in spreads {
            #expect(spread.positions.count == spread.cardCount)
            for (idx, pos) in spread.positions.enumerated() {
                #expect(pos.index == idx)
                #expect((0.0...1.0).contains(pos.normalizedX))
                #expect((0.0...1.0).contains(pos.normalizedY))
                for locale in TarotLocale.allCases {
                    #expect(!pos.title.resolve(locale).isEmpty)
                    #expect(!pos.description.resolve(locale).isEmpty)
                }
            }
        }
    }

    @Test("Elemental Dignity Synthesis and Yes/No Verdict compute trilingual insights")
    func spreadSynthesisAndYesNoVerdict() {
        let drawnYes = [
            DrawnCard(positionIndex: 0, cardId: "major-19", orientation: .upright, isRevealed: true),
        ]
        let yesNoSynthesis = SpreadSynthesisEngine.synthesize(
            spread: TarotSpreadsRegistry.yesNoSpread,
            topic: .career,
            drawnCards: drawnYes
        )
        #expect(yesNoSynthesis.dominantElement == .fire)
        #expect(yesNoSynthesis.yesNoVerdict?.answer == .yes)
        #expect((yesNoSynthesis.yesNoVerdict?.confidence ?? 0) >= 85)
        #expect(yesNoSynthesis.narrative.resolve(.zhTW).contains("大阿爾克那"))

        let triadCards = [
            DrawnCard(positionIndex: 0, cardId: "wands-01", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 1, cardId: "swords-01", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 2, cardId: "wands-06", orientation: .reversed, isRevealed: true),
        ]
        let triadSynthesis = SpreadSynthesisEngine.synthesize(
            spread: TarotSpreadsRegistry.threeTimeSpread,
            topic: .love,
            drawnCards: triadCards
        )
        #expect(triadSynthesis.dominantElement == .fire)
        #expect(triadSynthesis.dignityRelation == .harmonious)
        #expect(triadSynthesis.reversedCount == 1)
        #expect(!triadSynthesis.actionGuidance.resolve(.en).isEmpty)
    }

    @Test("Default TarotFeatureFlags hide AI Chat and Membership, and PersistenceStore round-trips safely")
    func featureFlagsAndPersistenceRoundTrip() {
        let flags = TarotFeatureFlags.default
        #expect(flags.enableAIChat == false)
        #expect(flags.enableMembership == false)

        let suiteName = "io.cosine.tarot.coretests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = TarotPersistenceStore(userDefaults: defaults)
        var prefs = store.loadPreferences()
        prefs.locale = .zhTW
        prefs.themePreset = .nebulaAmethyst
        store.savePreferences(prefs)
        #expect(store.loadPreferences().locale == .zhTW)
        #expect(store.loadPreferences().themePreset == .nebulaAmethyst)

        var rng = SeededSplitMix64RandomSource(seed: 777)
        let quiz = IntuitionQuizEngine.generateQuestion(using: &rng)
        #expect(quiz.optionCardIds.count == 4)
        #expect(quiz.optionCardIds[quiz.correctOptionIndex] == quiz.targetCardId)

        var progress = store.loadQuizProgress()
        IntuitionQuizEngine.recordAnswer(isCorrect: true, into: &progress)
        store.saveQuizProgress(progress)
        #expect(store.loadQuizProgress().totalCorrect == 1)
        #expect(store.loadQuizProgress().insightXP == 15)
    }
}

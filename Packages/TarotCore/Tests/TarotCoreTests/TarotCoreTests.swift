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

    @Test("QuestionDivinationAdvisor matches natural-language questions, topics, and synthesizes direct plain-language answers")
    func questionFirstDivinationAdvisorAndLegacyCompatibility() throws {
        // 1. Every topic exposes 4 distinct trilingual everyday preset questions & distinct spread orderings
        for topic in ReadingTopic.allCases {
            let presets = QuestionDivinationAdvisor.presetQuestions(for: topic)
            #expect(presets.count == 4)
            for locale in TarotLocale.allCases {
                let texts = presets.map { $0.question.resolve(locale) }
                #expect(Set(texts).count == 4)
                #expect(texts.allSatisfy { !$0.isEmpty })
                #expect(!topic.beginnerSubtitle.resolve(locale).isEmpty)
                #expect(!topic.questionInputPlaceholder.resolve(locale).isEmpty)
            }
            let orderedSpreads = QuestionDivinationAdvisor.recommendedSpreads(for: topic)
            #expect(orderedSpreads.count == TarotSpreadsRegistry.allSpreads.count)
        }

        #expect(QuestionDivinationAdvisor.recommendedSpreads(for: .love).first?.id == .loveVenus)
        #expect(QuestionDivinationAdvisor.recommendedSpreads(for: .decision).first?.id == .twoPaths)
        #expect(QuestionDivinationAdvisor.recommendedSpreads(for: .growth).first?.id == .threeMindBodySpirit)
        #expect(QuestionDivinationAdvisor.recommendedSpreads(for: .career).first?.id == .threeTime)

        // 2. Smart intent detection
        let polarPlan = QuestionDivinationAdvisor.recommendReadingPlan(
            question: "下周的面试能顺利通过吗？",
            topic: .career
        )
        #expect(polarPlan.recommendedDepth == .quickOne)
        #expect(polarPlan.spread.id == .yesNo)

        let twoChoicePlan = QuestionDivinationAdvisor.recommendReadingPlan(
            question: "去新公司还是留在现在的团队更好？",
            topic: .career
        )
        #expect(twoChoicePlan.recommendedDepth == .deepFive)
        #expect(twoChoicePlan.spread.id == .twoPaths)

        let loveHeartPlan = QuestionDivinationAdvisor.recommendReadingPlan(
            question: "TA内心深处是怎么看我的？",
            topic: .love
        )
        #expect(loveHeartPlan.recommendedDepth == .deepFive)
        #expect(loveHeartPlan.spread.id == .loveVenus)

        let overrideOnePlan = QuestionDivinationAdvisor.recommendReadingPlan(
            question: "去新公司还是留在现在的团队更好？",
            topic: .career,
            preferredDepth: .quickOne
        )
        #expect(overrideOnePlan.effectiveDepth == .quickOne)
        #expect(overrideOnePlan.spread.cardCount == 1)

        // 3. Two-Path 5-card question synthesis
        let fiveCards = [
            DrawnCard(positionIndex: 0, cardId: "major-06", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 1, cardId: "major-19", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 2, cardId: "major-21", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 3, cardId: "swords-08", orientation: .reversed, isRevealed: true),
            DrawnCard(positionIndex: 4, cardId: "major-16", orientation: .upright, isRevealed: true),
        ]
        let twoPathSynthesis = SpreadSynthesisEngine.synthesize(
            spread: TarotSpreadsRegistry.twoPathsSpread,
            topic: .decision,
            drawnCards: fiveCards,
            question: "选方案 A 还是方案 B？"
        )
        let answer = try #require(twoPathSynthesis.questionAnswer)
        #expect(answer.displayQuestion.zhCN == "选方案 A 还是方案 B？")
        #expect(answer.tone == .optionA)
        #expect(answer.twoPathComparison != nil)
        #expect((answer.twoPathComparison?.pathAScore ?? 0) > (answer.twoPathComparison?.pathBScore ?? 100))
        #expect(answer.slotInsights.count == 5)
        for locale in TarotLocale.allCases {
            #expect(!answer.directAnswer.resolve(locale).isEmpty)
            #expect(!answer.plainBreakdown.resolve(locale).isEmpty)
            #expect(!answer.watchOut.resolve(locale).isEmpty)
            #expect(!answer.timingHint.resolve(locale).isEmpty)
        }

        // 4. Legacy Build 7 JSON without `questionAnswer` decodes cleanly and resolves dynamically
        let legacySynthesis = SpreadSynthesis(
            dominantElement: .water,
            elementCounts: ["water": 1],
            majorCount: 0,
            reversedCount: 0,
            energyScore: 84,
            dignityRelation: .harmonious,
            yesNoVerdict: nil,
            headline: LocalizedText(zhCN: "水主导", zhTW: "水主導", en: "Water"),
            narrative: LocalizedText(zhCN: "顺流", zhTW: "順流", en: "Flow"),
            actionGuidance: LocalizedText(zhCN: "真诚沟通", zhTW: "真誠溝通", en: "Speak openly"),
            questionAnswer: nil
        )
        let legacyRecord = ReadingRecord(
            spreadId: .daily,
            topic: .love,
            question: "他会联系我吗？",
            drawnCards: [DrawnCard(positionIndex: 0, cardId: "cups-02", orientation: .upright, isRevealed: true)],
            synthesis: legacySynthesis
        )
        let encoded = try JSONEncoder().encode(legacyRecord)
        let decoded = try JSONDecoder().decode(ReadingRecord.self, from: encoded)
        #expect(decoded.synthesis.questionAnswer == nil)
        let resolvedFallback = SpreadSynthesisEngine.resolveQuestionAnswer(for: decoded)
        #expect(resolvedFallback.displayQuestion.zhCN == "他会联系我吗？")
        #expect(!resolvedFallback.directAnswer.zhCN.isEmpty)
    }
}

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

    @Test("All 8 spreads define matching position counts and normalized spatial coordinates")
    func eightSpreadsIntegrity() {
        let spreads = TarotSpreadsRegistry.allSpreads
        #expect(spreads.count == 8)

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

    @Test("Answers follow the question: how-to gets advice, feelings gets their card, yes/no keeps the verdict")
    func answersFollowQuestionIntent() throws {
        #expect(QuestionDivinationAdvisor.detectIntent("现在在吵架，你觉得我要怎么办") == .howTo)
        #expect(QuestionDivinationAdvisor.detectIntent("為什麼我最近工作總是不順") == .why)
        #expect(QuestionDivinationAdvisor.detectIntent("TA心里是怎么看我的") == .feelings)
        #expect(QuestionDivinationAdvisor.detectIntent("下周面试能过吗") == .yesNo)

        let five = [("major-13", CardOrientation.upright), ("cups-10", .reversed), ("wands-09", .reversed), ("swords-02", .upright), ("pentacles-13", .upright)]
            .enumerated().map { DrawnCard(positionIndex: $0.offset, cardId: $0.element.0, orientation: $0.element.1, isRevealed: true) }
        let howTo = try #require(SpreadSynthesisEngine.synthesize(
            spread: TarotSpreadsRegistry.loveVenusSpread, topic: .love, drawnCards: five,
            question: "现在在吵架，你觉得我要怎么办，她在哭但是我没有管"
        ).questionAnswer)
        #expect(howTo.conclusionBadge.zhCN == "先去安抚对方")
        #expect(howTo.directAnswer.zhCN.contains("先顾对方的情绪"))
        #expect(!howTo.directAnswer.zhCN.contains("整体偏顺"))

        let feelings = try #require(SpreadSynthesisEngine.synthesize(
            spread: TarotSpreadsRegistry.loveVenusSpread, topic: .love, drawnCards: five, question: "TA心里是怎么看我的"
        ).questionAnswer)
        #expect(feelings.directAnswer.zhCN.hasPrefix("代表对方的是圣杯十"))
    }

    @Test("Phone sign-in stays hidden unless explicitly launched with it, and old flag payloads still decode")
    func phoneLoginFlagDefaultsOff() throws {
        #expect(TarotFeatureFlags.default.enablePhoneLogin == false)
        #expect(TarotFeatureFlags.fromBundle(.main, arguments: []).enablePhoneLogin == false)
        #expect(TarotFeatureFlags.fromBundle(.main, arguments: ["--ui-testing", "--enable-phone-login"]).enablePhoneLogin == true)

        let legacy = Data(#"{"enableAIChat":false,"enableMembership":false,"enableICloudSync":true}"#.utf8)
        let decoded = try JSONDecoder().decode(TarotFeatureFlags.self, from: legacy)
        #expect(decoded.enableICloudSync == true)
        #expect(decoded.enablePhoneLogin == false)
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

    @Test("Sign in with Apple, Phone OTP verification, Keychain vault fallback, Guest reading merge & Account deletion")
    func appleAndPhoneAuthenticationAndAccountMigration() async throws {
        // 1. Phone number regional validation & masking
        #expect(PhoneNumberValidator.validate(rawNumber: "12345", region: .cnMainland) == nil)
        let cnValid = try #require(PhoneNumberValidator.validate(rawNumber: "138 0013 8899", region: .cnMainland))
        #expect(cnValid.e164 == "+8613800138899")
        #expect(cnValid.maskedDisplay == "+86 138****8899")

        let twValid = try #require(PhoneNumberValidator.validate(rawNumber: "0912-345-678", region: .taiwan))
        #expect(twValid.e164 == "+886912345678")

        let suiteName = "io.cosine.tarot.authtests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let vault = TarotSecureAccountVault(
            serviceIdentifier: "io.cosine.tarot.authtests.\(UUID().uuidString)",
            userDefaults: defaults,
            preferKeychain: false
        )
        let auth = DefaultTarotAuthService(
            vault: vault,
            remoteBaseURL: nil,
            cooldownSeconds: 0,
            codeTTLSeconds: 300,
            maxFailedAttempts: 3,
            randomSource: SeededSplitMix64RandomSource(seed: 4242)
        )

        #expect(auth.currentAccount == nil)
        #expect(auth.isRemoteSMSGatewayConfigured == false)

        // 2. Phone OTP send, wrong-code rejection, and verified sign-in
        let challenge = try await auth.sendPhoneOTP(region: .cnMainland, rawPhone: "13800138899")
        let previewCode = try #require(challenge.previewCodeIfLocal)
        #expect(previewCode.count == 6)

        await #expect(throws: TarotAuthError.invalidVerificationCode) {
            _ = try await auth.verifyPhoneOTP(region: .cnMainland, rawPhone: "13800138899", code: "000000")
        }

        let phoneAccount = try await auth.verifyPhoneOTP(
            region: .cnMainland,
            rawPhone: "13800138899",
            code: previewCode
        )
        #expect(phoneAccount.provider == .phone)
        #expect(phoneAccount.maskedPhone == "+86 138****8899")
        #expect(auth.currentAccount?.userId == phoneAccount.userId)

        let renamed = try auth.updateDisplayName("星河旅人")
        #expect(renamed.displayName == "星河旅人")
        auth.signOut()
        #expect(auth.currentAccount == nil)

        // 3. Sign in with Apple caches first-time fullName/email across subsequent repeat sign-ins
        let firstApple = try await auth.signInWithApple(
            credential: AppleSignInCredentialPayload(
                appleUserIdentifier: "001892.abcdef123456.0924",
                fullName: "Cosine Seeker",
                email: "seeker@privaterelay.appleid.com"
            )
        )
        #expect(firstApple.provider == .apple)
        #expect(firstApple.displayName == "Cosine Seeker")
        #expect(firstApple.email == "seeker@privaterelay.appleid.com")

        auth.signOut()
        let repeatApple = try await auth.signInWithApple(
            credential: AppleSignInCredentialPayload(
                appleUserIdentifier: "001892.abcdef123456.0924",
                fullName: nil,
                email: nil
            )
        )
        #expect(repeatApple.displayName == "Cosine Seeker")
        #expect(repeatApple.email == "seeker@privaterelay.appleid.com")

        // 4. Guest reading merges into bound account & purges cleanly on account deletion
        let persistence = TarotPersistenceStore(userDefaults: defaults)
        let sampleDrawn = [DrawnCard(positionIndex: 0, cardId: "major-17", orientation: .upright, isRevealed: true)]
        let guestRecord = ReadingRecord(
            spreadId: .daily,
            topic: .general,
            question: "今天的星象指引？",
            drawnCards: sampleDrawn,
            synthesis: SpreadSynthesisEngine.synthesize(
                spread: TarotSpreadsRegistry.dailySpread,
                topic: .general,
                drawnCards: sampleDrawn,
                question: "今天的星象指引？"
            )
        )
        persistence.saveReadings([guestRecord], accountId: nil)
        #expect(persistence.loadReadings(accountId: nil).count == 1)

        let merged = persistence.mergeGuestDataIntoAccount(accountId: repeatApple.userId)
        #expect(merged.readings.count == 1)
        #expect(persistence.loadReadings(accountId: nil).isEmpty)
        #expect(persistence.loadReadings(accountId: repeatApple.userId).count == 1)

        let deletedId = try #require(auth.deleteCurrentAccount())
        persistence.purgeAccountData(accountId: deletedId)
        #expect(auth.currentAccount == nil)
        #expect(persistence.loadReadings(accountId: deletedId).isEmpty)
    }

    @Test("TarotFontScale presets scale monotonically and legacy TarotUserPreferences decode safely to standard")
    func fontScalePresetsAndLegacyPreferencesCompatibility() throws {
        let allScales = TarotFontScale.allCases
        #expect(allScales == [.compact, .standard, .large, .extraLarge])

        var previousBodyScale = 0.0
        var previousChromeScale = 0.0
        for scale in allScales {
            #expect(scale.scaleFactor > previousBodyScale)
            #expect(scale.chromeScaleFactor > previousChromeScale)
            previousBodyScale = scale.scaleFactor
            previousChromeScale = scale.chromeScaleFactor

            for locale in TarotLocale.allCases {
                #expect(!scale.localizedName.resolve(locale).isEmpty)
                #expect(!TarotStrings.fontSizeLabel.resolve(locale).isEmpty)
                #expect(!TarotStrings.fontSizePreviewTitle.resolve(locale).isEmpty)
                #expect(!TarotStrings.fontSizePreviewSample.resolve(locale).isEmpty)
            }
        }
        #expect(TarotFontScale.standard.scaleFactor == 1.0)
        #expect(TarotFontScale.standard.chromeScaleFactor == 1.0)

        // Legacy Build 11 JSON payload without `fontScale` key must decode cleanly to `.standard`
        let legacyJSON = """
        {
          "locale": "zh-CN",
          "themePreset": "aetherAbyss",
          "enableHaptics": true,
          "allowReversedCards": true
        }
        """
        let legacyData = try #require(legacyJSON.data(using: .utf8))
        let decodedLegacy = try JSONDecoder().decode(TarotUserPreferences.self, from: legacyData)
        #expect(decodedLegacy.fontScale == .standard)
        #expect(decodedLegacy.locale == .zhCN)
        #expect(decodedLegacy.themePreset == .aetherAbyss)

        // Round-trip persistence of user-chosen `.large` and `.extraLarge`
        let suiteName = "io.cosine.tarot.fontscaletests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = TarotPersistenceStore(userDefaults: defaults)
        var prefs = store.loadPreferences()
        #expect(prefs.fontScale == .standard)
        prefs.fontScale = .extraLarge
        store.savePreferences(prefs)
        #expect(store.loadPreferences().fontScale == .extraLarge)
    }

    @Test("Dynamic QuestionPromptPlan generates question-tailored sub-prompts across all 24 presets and custom NL questions without generic Option A/B")
    func dynamicQuestionPromptGenerationEliminatesGenericPlaceholders() throws {
        // 1. Preset `decision_1`: "面对眼前的事，我是该果断出手推进，还是暂缓等待时机？"
        let decision1 = try #require(
            QuestionDivinationAdvisor.presetQuestions(for: .decision).first(where: { $0.id == "decision_1" })
        )
        let plan5 = QuestionDivinationAdvisor.recommendReadingPlan(
            question: decision1.question.zhCN,
            topic: .decision,
            preferredDepth: .deepFive
        )
        #expect(plan5.spread.id == .twoPaths)

        let promptPlan = QuestionDivinationAdvisor.buildQuestionPromptPlan(
            question: decision1.question.zhCN,
            topic: .decision,
            spread: plan5.spread
        )
        #expect(promptPlan.isAIGenerated == false)
        #expect(promptPlan.choiceALabel?.zhCN.contains("果断出手") == true)
        #expect(promptPlan.choiceBLabel?.zhCN.contains("暂缓等待") == true)
        #expect(promptPlan.slotPrompts.count == 5)

        for slot in promptPlan.slotPrompts {
            for locale in TarotLocale.allCases {
                let badge = slot.badgeLabel.resolve(locale)
                let question = slot.promptQuestion.resolve(locale)
                #expect(!badge.isEmpty)
                #expect(!question.isEmpty)
                #expect(!badge.contains("方案 A"))
                #expect(!badge.contains("方案 B"))
                #expect(!question.contains("方案 A"))
                #expect(!question.contains("方案 B"))
                #expect(!badge.contains("Option A"))
                #expect(!badge.contains("Option B"))
            }
        }
        #expect(promptPlan.slotPrompt(at: 1)?.badgeLabel.zhCN.contains("果断出手") == true)
        #expect(promptPlan.slotPrompt(at: 3)?.badgeLabel.zhCN.contains("暂缓等待") == true)

        // Verify full 5-card synthesis for `decision_1` also carries bespoke path titles and zero "方案 A / 方案 B"
        let drawnFive = [
            DrawnCard(positionIndex: 0, cardId: "major-01", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 1, cardId: "major-07", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 2, cardId: "major-19", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 3, cardId: "swords-04", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 4, cardId: "cups-04", orientation: .reversed, isRevealed: true),
        ]
        let synthesis = SpreadSynthesisEngine.synthesize(
            spread: plan5.spread,
            topic: .decision,
            drawnCards: drawnFive,
            question: decision1.question.zhCN
        )
        let answer = try #require(synthesis.questionAnswer)
        let comparison = try #require(answer.twoPathComparison)
        #expect(comparison.pathATitle.zhCN.contains("果断出手"))
        #expect(comparison.pathBTitle.zhCN.contains("暂缓等待"))
        #expect(!comparison.pathATitle.zhCN.contains("方案 A"))
        #expect(!comparison.pathBTitle.zhCN.contains("方案 B"))
        #expect(!answer.directAnswer.zhCN.contains("方案 A"))
        #expect(!answer.directAnswer.zhCN.contains("方案 B"))
        #expect(!answer.plainBreakdown.zhCN.contains("方案 A"))
        #expect(!answer.plainBreakdown.zhCN.contains("方案 B"))
        #expect(answer.slotInsights.allSatisfy { !$0.plainRoleTitle.zhCN.contains("方案 A") && !$0.plainRoleTitle.zhCN.contains("方案 B") })

        // 2. All 24 presets across all reading depths produce complete trilingual slotPrompts
        for topic in ReadingTopic.allCases {
            for preset in QuestionDivinationAdvisor.presetQuestions(for: topic) {
                for depth in ReadingDepthMode.allCases {
                    let recommended = QuestionDivinationAdvisor.recommendReadingPlan(
                        question: preset.question.zhCN,
                        topic: topic,
                        preferredDepth: depth
                    )
                    let generated = QuestionDivinationAdvisor.buildQuestionPromptPlan(
                        question: preset.question.zhCN,
                        topic: topic,
                        spread: recommended.spread
                    )
                    #expect(generated.slotPrompts.count == recommended.spread.cardCount)
                    for slot in generated.slotPrompts {
                        #expect(!slot.badgeLabel.zhCN.isEmpty)
                        #expect(!slot.badgeLabel.zhTW.isEmpty)
                        #expect(!slot.badgeLabel.en.isEmpty)
                        #expect(!slot.promptQuestion.zhCN.isEmpty)
                        #expect(!slot.promptQuestion.zhTW.isEmpty)
                        #expect(!slot.promptQuestion.en.isEmpty)
                    }
                }
            }
        }

        // 3. Custom natural-language binary questions in zh-CN and English extract real choices
        let customCN = QuestionDivinationAdvisor.buildQuestionPromptPlan(
            question: "我是该先考研深造，还是直接进大厂工作？",
            topic: .career,
            spread: TarotSpreadsRegistry.twoPathsSpread
        )
        #expect(customCN.choiceALabel?.zhCN.contains("考研深造") == true)
        #expect(customCN.choiceBLabel?.zhCN.contains("进大厂工作") == true)
        #expect(customCN.slotPrompt(at: 1)?.promptQuestion.zhCN.contains("考研深造") == true)
        #expect(customCN.slotPrompt(at: 3)?.promptQuestion.zhCN.contains("进大厂工作") == true)

        let customEN = QuestionDivinationAdvisor.buildQuestionPromptPlan(
            question: "Should I relocate to Tokyo or stay in Vancouver?",
            topic: .decision,
            spread: TarotSpreadsRegistry.twoPathsSpread
        )
        #expect(customEN.choiceALabel?.en.lowercased().contains("relocate to tokyo") == true)
        #expect(customEN.choiceBLabel?.en.lowercased().contains("stay in vancouver") == true)

        // 4. Independent 1-card & 3-card depths on a two-choice question still weave both choices naturally
        let decisionThreePlan = QuestionDivinationAdvisor.recommendReadingPlan(
            question: decision1.question.zhCN,
            topic: .decision,
            preferredDepth: .storyThree
        )
        #expect(decisionThreePlan.effectiveDepth == .storyThree)
        #expect(decisionThreePlan.spread.cardCount == 3)
        let decisionThreePrompts = QuestionDivinationAdvisor.buildQuestionPromptPlan(
            question: decision1.question.zhCN,
            topic: .decision,
            spread: decisionThreePlan.spread
        )
        #expect(decisionThreePrompts.slotPrompt(at: 0)?.promptQuestion.zhCN.contains("果断出手") == true)
        #expect(decisionThreePrompts.slotPrompt(at: 1)?.promptQuestion.zhCN.contains("暂缓等待") == true)
        #expect(decisionThreePrompts.slotPrompt(at: 2)?.badgeLabel.zhCN == "拍板方向")

        // Empty non-decision 5-card plan uses topic-tailored contrast instead of literal "方案 A / 方案 B",
        // and explicit 1-card empty general plan avoids colliding with Daily Oracle (`.daily`).
        let emptyCareerFive = QuestionDivinationAdvisor.recommendReadingPlan(
            question: "",
            topic: .career,
            preferredDepth: .deepFive
        )
        #expect(!emptyCareerFive.plainModeTitle.zhCN.contains("方案 A"))
        let emptyGeneralOne = QuestionDivinationAdvisor.recommendReadingPlan(
            question: "",
            topic: .general,
            preferredDepth: .quickOne
        )
        #expect(emptyGeneralOne.spread.id == .yesNo)
    }

    @Test("A non-binary 5-card question never routes to the two-path spread and its answer invents no options")
    func nonBinaryFiveCardQuestionAvoidsInventedOptions() throws {
        let fiveCards = [
            DrawnCard(positionIndex: 0, cardId: "major-06", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 1, cardId: "major-19", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 2, cardId: "major-21", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 3, cardId: "swords-08", orientation: .reversed, isRevealed: true),
            DrawnCard(positionIndex: 4, cardId: "major-16", orientation: .upright, isRevealed: true),
        ]
        let questions: [(String, ReadingTopic)] = [
            ("我心里挂念的这件事，接下来会顺利解决吗？", .general),
            ("我心里挂念的这件事，接下来会顺利解决吗？", .career),
            ("这笔钱的事最后能顺利吗？", .wealth),
            ("我还是很焦虑，该怎么办？", .general),
        ]
        // Options that the old fallback invented for non-choice questions
        let forbidden = [
            "暂缓稳守", "暫緩穩守", "Pause & Observe", "Pause and Observe",
            "果断出手推进", "果斷出手推進", "Act Decisively Now",
            "更建议选择", "倾向选", "傾向選", "Leans toward",
            "方案 A", "方案 B", "Option A", "Option B",
        ]

        for (question, topic) in questions {
            let plan = QuestionDivinationAdvisor.recommendReadingPlan(
                question: question,
                topic: topic,
                preferredDepth: .deepFive
            )
            #expect(plan.spread.id != .twoPaths)
            #expect(plan.spread.id == .fiveGeneral)
            #expect(plan.isTwoChoiceQuestion == false)

            let synthesis = SpreadSynthesisEngine.synthesize(
                spread: plan.spread,
                topic: topic,
                drawnCards: fiveCards,
                question: question
            )
            let answer = try #require(synthesis.questionAnswer)
            #expect(answer.twoPathComparison == nil)
            #expect(answer.slotInsights.count == 5)

            var texts: [LocalizedText] = [
                answer.conclusionBadge,
                answer.directAnswer,
                answer.plainBreakdown,
                answer.watchOut,
                answer.timingHint,
            ]
            texts += answer.actionSteps
            for text in texts {
                for locale in TarotLocale.allCases {
                    let value = text.resolve(locale)
                    #expect(!value.isEmpty)
                    for token in forbidden {
                        #expect(!value.contains(token))
                    }
                }
            }
        }
    }

    @Test("A real binary 5-card question keeps the two-path comparison and uses the user's own options")
    func realBinaryFiveCardQuestionKeepsUserOptions() throws {
        let question = "我该跳槽还是留下？"
        let fiveCards = [
            DrawnCard(positionIndex: 0, cardId: "major-06", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 1, cardId: "major-19", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 2, cardId: "major-21", orientation: .upright, isRevealed: true),
            DrawnCard(positionIndex: 3, cardId: "swords-08", orientation: .reversed, isRevealed: true),
            DrawnCard(positionIndex: 4, cardId: "major-16", orientation: .upright, isRevealed: true),
        ]
        let plan = QuestionDivinationAdvisor.recommendReadingPlan(
            question: question,
            topic: .career,
            preferredDepth: .deepFive
        )
        #expect(plan.spread.id == .twoPaths)
        #expect(plan.isTwoChoiceQuestion == true)

        let promptPlan = QuestionDivinationAdvisor.buildQuestionPromptPlan(
            question: question,
            topic: .career,
            spread: plan.spread
        )
        #expect(promptPlan.choiceALabel?.zhCN.contains("跳槽") == true)
        #expect(promptPlan.choiceBLabel?.zhCN.contains("留下") == true)

        let synthesis = SpreadSynthesisEngine.synthesize(
            spread: plan.spread,
            topic: .career,
            drawnCards: fiveCards,
            question: question
        )
        let answer = try #require(synthesis.questionAnswer)
        let comparison = try #require(answer.twoPathComparison)
        #expect(comparison.pathATitle.zhCN.contains("跳槽"))
        #expect(comparison.pathBTitle.zhCN.contains("留下"))
    }
}

import Foundation
import Testing
@testable import TarotKit

@Suite("TarotKit Domain & Dormant Extension Ports")
struct TarotKitTests {
    @Test("Trilingual localization resolves zh-CN, zh-TW, and en accurately")
    func localizationResolvesAllThreeLanguages() {
        let text = LocalizedText(zhCN: "星璃塔罗", zhTW: "星璃塔羅", en: "Aether Tarot")
        #expect(text.resolve(.zhCN) == "星璃塔罗")
        #expect(text.resolve(.zhTW) == "星璃塔羅")
        #expect(text.resolve(.en) == "Aether Tarot")

        #expect(TarotLocale.detectSystemDefault(preferredLanguages: ["zh-Hant-TW"]) == .zhTW)
        #expect(TarotLocale.detectSystemDefault(preferredLanguages: ["zh-HK"]) == .zhTW)
        #expect(TarotLocale.detectSystemDefault(preferredLanguages: ["zh-Hans-CN"]) == .zhCN)
        #expect(TarotLocale.detectSystemDefault(preferredLanguages: ["en-US"]) == .en)
    }

    @Test("Deterministic shuffle, cut, and draw preserve card uniqueness and respect reversal toggle")
    func shuffleCutAndDrawMechanics() {
        let sampleDeck: [TarotCard] = (0..<12).map { idx in
            TarotCard(
                id: "card-\(idx)",
                index: idx,
                arcana: .major,
                suit: .major,
                number: idx,
                roman: "\(idx)",
                element: .spirit,
                astrology: LocalizedText(zhCN: "星", zhTW: "星", en: "Star"),
                yesNoPolarity: .yes,
                motif: .eightPointStar,
                name: LocalizedText(zhCN: "牌\(idx)", zhTW: "牌\(idx)", en: "Card \(idx)"),
                uprightKeywords: LocalizedList(zhCN: ["光"], zhTW: ["光"], en: ["Light"]),
                reversedKeywords: LocalizedList(zhCN: ["影"], zhTW: ["影"], en: ["Shadow"]),
                uprightMeaning: CardDimensionMeaning(
                    summary: LocalizedText(zhCN: "正", zhTW: "正", en: "Up"),
                    love: LocalizedText(zhCN: "爱", zhTW: "愛", en: "Love"),
                    career: LocalizedText(zhCN: "业", zhTW: "業", en: "Work"),
                    wealth: LocalizedText(zhCN: "财", zhTW: "財", en: "Wealth"),
                    advice: LocalizedText(zhCN: "行", zhTW: "行", en: "Act")
                ),
                reversedMeaning: CardDimensionMeaning(
                    summary: LocalizedText(zhCN: "逆", zhTW: "逆", en: "Rev"),
                    love: LocalizedText(zhCN: "爱", zhTW: "愛", en: "Love"),
                    career: LocalizedText(zhCN: "业", zhTW: "業", en: "Work"),
                    wealth: LocalizedText(zhCN: "财", zhTW: "財", en: "Wealth"),
                    advice: LocalizedText(zhCN: "思", zhTW: "思", en: "Reflect")
                ),
                affirmation: LocalizedText(zhCN: "安", zhTW: "安", en: "Peace")
            )
        }

        var rng1 = SeededSplitMix64RandomSource(seed: 42)
        var rng2 = SeededSplitMix64RandomSource(seed: 42)
        let shuffled1 = TarotShuffleEngine.shuffle(sampleDeck, using: &rng1)
        let shuffled2 = TarotShuffleEngine.shuffle(sampleDeck, using: &rng2)
        #expect(shuffled1 == shuffled2)
        #expect(Set(shuffled1.map(\.id)).count == 12)

        let cutDeck = TarotShuffleEngine.cut(shuffled1, ratio: 0.4)
        #expect(cutDeck.count == 12)
        #expect(cutDeck != shuffled1)

        let uprightOnly = TarotShuffleEngine.draw(
            from: cutDeck,
            selectedDeckIndices: [2, 2, 7],
            allowReversals: false,
            using: &rng1
        )
        #expect(uprightOnly.count == 3)
        #expect(Set(uprightOnly.map(\.cardId)).count == 3)
        #expect(uprightOnly.allSatisfy { $0.orientation == .upright })
    }

    @Test("Astronomical moon phase and Birth Tarot numerology return valid bounded results")
    func moonPhaseAndBirthTarotCalculations() {
        let refNewMoon = Date(timeIntervalSince1970: 947_182_440)
        let newMoonSnap = TarotAstrologyEngine.moonPhase(at: refNewMoon)
        #expect(newMoonSnap.phase == .newMoon)
        #expect(newMoonSnap.illuminationPercent == 0)

        let fullMoonDate = Date(timeIntervalSince1970: 947_182_440 + 14.765 * 86_400)
        let fullMoonSnap = TarotAstrologyEngine.moonPhase(at: fullMoonDate)
        #expect(fullMoonSnap.phase == .fullMoon)
        #expect(fullMoonSnap.illuminationPercent >= 98)

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        let bday = cal.date(from: DateComponents(year: 1998, month: 11, day: 24)) ?? Date()
        let birthReading = TarotAstrologyEngine.calculateBirthTarot(birthDate: bday, referenceYear: 2026, calendar: cal)
        #expect((0...21).contains(birthReading.personalityMajorNumber))
        #expect((0...21).contains(birthReading.soulMajorNumber))
        #expect((0...21).contains(birthReading.yearlyMajorNumber))
    }

    @Test("Dormant AI and Membership ports stay completely hidden by default and activate cleanly when flagged")
    func dormantAIAndMembershipBehavior() async {
        let dormantEntitlements = DefaultEntitlementService(
            isMembershipSystemEnabled: false,
            isAIChatEnabled: false,
            currentTier: .free
        )
        #expect(dormantEntitlements.isMembershipUIVisible == false)
        #expect(dormantEntitlements.evaluate(.aiFollowUpChat) == .hidden)
        #expect(dormantEntitlements.evaluate(.bespokeReaderPersona) == .hidden)
        #expect(dormantEntitlements.evaluate(.unlimitedCelticCross) == .allowed)

        let dormantAI = DormantNoOpAIService()
        #expect(dormantAI.isAvailable == false)
        let req = AIConsultationRequest(
            readingId: "r-1",
            spreadName: "Three Card",
            topic: .career,
            userQuestion: "Next step?",
            locale: .zhTW,
            persona: .bespoke(title: "星辰导师", systemDirective: "Custom VIP mentor"),
            cards: [
                AIConsultationCardContext(
                    positionTitle: "Present",
                    cardName: "The Star",
                    orientation: .upright,
                    element: .air,
                    coreMeaning: "Hope and renewal"
                ),
            ],
            synthesisSummary: "Harmonious air energy",
            followUpPrompt: "How should I prepare?"
        )

        var caughtError: TarotAIServiceError?
        do {
            for try await _ in dormantAI.streamConsultation(req) {}
        } catch let err as TarotAIServiceError {
            caughtError = err
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
        #expect(caughtError == .featureDisabled)

        // Verify prompt builder generates complete trilingual context when enabled in future
        let messages = TarotAIPromptBuilder.buildMessages(for: req)
        #expect(messages.count == 2)
        #expect(messages[0].content.contains("繁體中文"))
        #expect(messages[0].content.contains("The Star"))

        // Verify future VIP tier gating
        let activeFreeEntitlements = DefaultEntitlementService(
            isMembershipSystemEnabled: true,
            isAIChatEnabled: true,
            currentTier: .free
        )
        #expect(activeFreeEntitlements.isMembershipUIVisible == true)
        #expect(activeFreeEntitlements.evaluate(.aiFollowUpChat) == .requiresUpgrade(minimumTier: .starlightPlus))
        #expect(activeFreeEntitlements.evaluate(.bespokeReaderPersona) == .requiresUpgrade(minimumTier: .aetherBespoke))

        let activeBespokeEntitlements = DefaultEntitlementService(
            isMembershipSystemEnabled: true,
            isAIChatEnabled: true,
            currentTier: .aetherBespoke
        )
        #expect(activeBespokeEntitlements.evaluate(.aiFollowUpChat) == .allowed)
        #expect(activeBespokeEntitlements.evaluate(.bespokeReaderPersona) == .allowed)

        // Verify dormant AI Question-Prompt Decomposition port stays disabled by default and builds structured prompts
        let dormantPromptService = DormantNoOpQuestionPromptService()
        #expect(dormantPromptService.isAvailable == false)
        let fallbackPlan = QuestionPromptPlan(
            sourceQuestion: "面对眼前的事，我是该果断出手推进，还是暂缓等待时机？",
            topic: .decision,
            spreadId: .twoPaths,
            focusSubject: LocalizedText(zhCN: "眼前的事", zhTW: "眼前的事", en: "the situation ahead"),
            choiceALabel: LocalizedText(zhCN: "果断出手推进", zhTW: "果斷出手推進", en: "Act decisively now"),
            choiceBLabel: LocalizedText(zhCN: "暂缓等待时机", zhTW: "暫緩等待時機", en: "Wait for better timing"),
            slotPrompts: [],
            isAIGenerated: false
        )
        let promptReq = QuestionPromptGenerationRequest(
            userQuestion: "面对眼前的事，我是该果断出手推进，还是暂缓等待时机？",
            topic: .decision,
            spreadId: .twoPaths,
            positionKeys: ["heart", "pathA_flow", "pathA_outcome", "pathB_flow", "pathB_outcome"],
            locale: .zhCN,
            fallbackPlan: fallbackPlan
        )
        var promptCaughtError: TarotAIServiceError?
        do {
            _ = try await dormantPromptService.generatePromptPlan(promptReq)
        } catch let err as TarotAIServiceError {
            promptCaughtError = err
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
        #expect(promptCaughtError == .featureDisabled)

        let decompositionMsgs = TarotAIPromptBuilder.buildQuestionDecompositionMessages(for: promptReq)
        #expect(decompositionMsgs.count == 2)
        #expect(decompositionMsgs[0].content.contains("方案 A / 方案 B"))
        #expect(decompositionMsgs[1].content.contains("果断出手推进"))
        #expect(decompositionMsgs[1].content.contains("pathA_flow"))
    }
}

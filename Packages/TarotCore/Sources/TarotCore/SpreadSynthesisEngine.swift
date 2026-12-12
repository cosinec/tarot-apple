import Foundation
import TarotKit

/// Computes holistic Elemental Dignity, Major Arcana density, Reversal cadence, and Yes/No verdicts.
public enum SpreadSynthesisEngine {
    public static func synthesize(
        spread: TarotSpread,
        topic: ReadingTopic,
        drawnCards: [DrawnCard],
        question: String = "",
        catalog: [String: TarotCard] = TarotDeckCatalog.cardsById
    ) -> SpreadSynthesis {
        let resolvedPairs: [(DrawnCard, TarotCard)] = drawnCards.compactMap { drawn in
            guard let card = catalog[drawn.cardId] else { return nil }
            return (drawn, card)
        }

        var counts: [TarotElement: Int] = [:]
        var majorCount = 0
        var reversedCount = 0

        for (drawn, card) in resolvedPairs {
            counts[card.element, default: 0] += 1
            if card.arcana == .major { majorCount += 1 }
            if drawn.orientation == .reversed { reversedCount += 1 }
        }

        let total = max(1, resolvedPairs.count)
        let dominant = counts.max { lhs, rhs in
            if lhs.value == rhs.value {
                return lhs.key.rawValue > rhs.key.rawValue
            }
            return lhs.value < rhs.value
        }?.key ?? .spirit

        let dignity = classifyDignity(counts: counts, total: total)
        let energyScore = computeEnergyScore(
            dignity: dignity,
            majorCount: majorCount,
            reversedCount: reversedCount,
            total: total,
            resolvedPairs: resolvedPairs
        )

        let yesNoVerdict: YesNoVerdict? = (spread.id == .yesNo || total == 1)
            ? computeYesNoVerdict(resolvedPairs: resolvedPairs)
            : nil

        let headline = buildHeadline(dominant: dominant, dignity: dignity)
        let narrative = buildNarrative(
            dominant: dominant,
            dignity: dignity,
            majorCount: majorCount,
            reversedCount: reversedCount,
            total: total
        )
        let actionGuidance = buildActionGuidance(
            dominant: dominant,
            topic: topic,
            reversedCount: reversedCount,
            total: total,
            resolvedPairs: resolvedPairs
        )

        var stringKeyedCounts: [String: Int] = [:]
        for element in TarotElement.allCases {
            stringKeyedCounts[element.rawValue] = counts[element, default: 0]
        }

        let questionAnswer = QuestionDivinationAdvisor.buildQuestionAnswer(
            question: question,
            spread: spread,
            topic: topic,
            drawnCards: drawnCards,
            energyScore: energyScore,
            dominantElement: dominant,
            yesNoVerdict: yesNoVerdict,
            catalog: catalog
        )

        return SpreadSynthesis(
            dominantElement: dominant,
            elementCounts: stringKeyedCounts,
            majorCount: majorCount,
            reversedCount: reversedCount,
            energyScore: energyScore,
            dignityRelation: dignity,
            yesNoVerdict: yesNoVerdict,
            headline: headline,
            narrative: narrative,
            actionGuidance: actionGuidance,
            questionAnswer: questionAnswer
        )
    }

    /// Resolves a personalized `QuestionReadingAnswer` for both new readings and legacy Build 7 persisted records.
    public static func resolveQuestionAnswer(
        for record: ReadingRecord,
        catalog: [String: TarotCard] = TarotDeckCatalog.cardsById
    ) -> QuestionReadingAnswer {
        if let existing = record.synthesis.questionAnswer {
            return existing
        }
        let spread = TarotSpreadsRegistry.spread(for: record.spreadId)
        return QuestionDivinationAdvisor.buildQuestionAnswer(
            question: record.question,
            spread: spread,
            topic: record.topic,
            drawnCards: record.drawnCards,
            energyScore: record.synthesis.energyScore,
            dominantElement: record.synthesis.dominantElement,
            yesNoVerdict: record.synthesis.yesNoVerdict,
            catalog: catalog
        )
    }

    private static func classifyDignity(counts: [TarotElement: Int], total: Int) -> DignityRelation {
        let fire = counts[.fire, default: 0]
        let water = counts[.water, default: 0]
        let air = counts[.air, default: 0]
        let earth = counts[.earth, default: 0]
        let maxCount = counts.values.max() ?? 0

        if total >= 2 && Double(maxCount) / Double(total) >= 0.70 {
            return .amplified
        }
        let hasTension = (fire > 0 && water > 0) || (air > 0 && earth > 0)
        let hasHarmony = (fire > 0 && air > 0) || (water > 0 && earth > 0)

        if hasHarmony && !hasTension {
            return .harmonious
        }
        if hasTension && !hasHarmony {
            return .tense
        }
        return .balanced
    }

    private static func computeEnergyScore(
        dignity: DignityRelation,
        majorCount: Int,
        reversedCount: Int,
        total: Int,
        resolvedPairs: [(DrawnCard, TarotCard)]
    ) -> Int {
        var score = 74
        switch dignity {
        case .amplified: score += 10
        case .harmonious: score += 12
        case .balanced: score += 8
        case .tense: score += 2
        }
        score += min(8, majorCount * 3)
        let reversalRatio = Double(reversedCount) / Double(total)
        score -= Int((reversalRatio * 14.0).rounded())

        for (drawn, card) in resolvedPairs {
            if card.yesNoPolarity == .yes && drawn.orientation == .upright {
                score += 2
            } else if card.yesNoPolarity == .no && drawn.orientation == .reversed {
                score += 1
            }
        }
        return min(98, max(52, score))
    }

    private static func computeYesNoVerdict(
        resolvedPairs: [(DrawnCard, TarotCard)]
    ) -> YesNoVerdict? {
        guard let (drawn, card) = resolvedPairs.first else { return nil }
        let isUpright = drawn.orientation == .upright
        let nameCN = card.name.zhCN
        let nameTW = card.name.zhTW
        let nameEN = card.name.en

        switch (card.yesNoPolarity, isUpright) {
        case (.yes, true):
            return YesNoVerdict(
                answer: .yes,
                confidence: 89,
                rationale: LocalizedText(
                    zhCN: "抽到\(nameCN)正位，答案是能成。条件对你有利，可以放心推进。",
                    zhTW: "抽到\(nameTW)正位，答案是能成。條件對你有利，可以放心推進。",
                    en: "\(nameEN) upright says yes. The conditions favor you, so you can move ahead."
                )
            )
        case (.yes, false):
            return YesNoVerdict(
                answer: .neutral,
                confidence: 66,
                rationale: LocalizedText(
                    zhCN: "抽到\(nameCN)逆位，方向是对的，但准备或时机还差一点。补齐细节再动更稳。",
                    zhTW: "抽到\(nameTW)逆位，方向是對的，但準備或時機還差一點。補齊細節再動更穩。",
                    en: "\(nameEN) reversed: the direction works, but preparation or timing needs one fix before you commit."
                )
            )
        case (.no, true):
            return YesNoVerdict(
                answer: .no,
                confidence: 82,
                rationale: LocalizedText(
                    zhCN: "抽到\(nameCN)正位，眼下硬推阻力大。先停一停，或换个做法，能少踩坑。",
                    zhTW: "抽到\(nameTW)正位，眼下硬推阻力大。先停一停，或換個做法，能少踩坑。",
                    en: "\(nameEN) upright says hold off. Pushing now meets strong resistance, so pausing protects you."
                )
            )
        case (.no, false):
            return YesNoVerdict(
                answer: .neutral,
                confidence: 64,
                rationale: LocalizedText(
                    zhCN: "抽到\(nameCN)逆位，之前的死结在松动。别重蹈覆辙，就有转机。",
                    zhTW: "抽到\(nameTW)逆位，之前的死結在鬆動。別重蹈覆轍，就有轉機。",
                    en: "\(nameEN) reversed: old blocks are loosening. Avoid repeating past mistakes and a way forward opens."
                )
            )
        case (.neutral, true):
            return YesNoVerdict(
                answer: .neutral,
                confidence: 72,
                rationale: LocalizedText(
                    zhCN: "抽到\(nameCN)正位，结果看你怎么拿捏。把原则定清楚，会往好的方向走。",
                    zhTW: "抽到\(nameTW)正位，結果看你怎麼拿捏。把原則定清楚，會往好的方向走。",
                    en: "\(nameEN) upright puts the outcome in your hands. Clear priorities tip it your way."
                )
            )
        case (.neutral, false):
            return YesNoVerdict(
                answer: .no,
                confidence: 70,
                rationale: LocalizedText(
                    zhCN: "抽到\(nameCN)逆位，信息还没看清，或者心里还在摇摆。先别急着拍板。",
                    zhTW: "抽到\(nameTW)逆位，資訊還沒看清，或者心裡還在搖擺。先別急著拍板。",
                    en: "\(nameEN) reversed: the facts are still unclear or you're torn. Wait for clarity before deciding."
                )
            )
        }
    }

    private static func buildHeadline(dominant: TarotElement, dignity: DignityRelation) -> LocalizedText {
        let elemCN = dominant.localizedName.zhCN
        let elemTW = dominant.localizedName.zhTW
        let elemEN = dominant.localizedName.en

        let relCN = dignity.localizedName.zhCN
        let relTW = dignity.localizedName.zhTW
        let relEN = dignity.localizedName.en

        return LocalizedText(
            zhCN: "\(elemCN)牌最多，\(relCN)",
            zhTW: "\(elemTW)牌最多，\(relTW)",
            en: "Mostly \(elemEN) cards, \(relEN)"
        )
    }

    private static func buildNarrative(
        dominant: TarotElement,
        dignity: DignityRelation,
        majorCount: Int,
        reversedCount: Int,
        total: Int
    ) -> LocalizedText {
        let elementInsight: LocalizedText
        switch dominant {
        case .fire:
            elementInsight = LocalizedText(
                zhCN: "火元素最多，光想不做没用，主动去推才会有进展。",
                zhTW: "火元素最多，光想不做沒用，主動去推才會有進展。",
                en: "Fire leads here, so acting directly moves things more than waiting."
            )
        case .water:
            elementInsight = LocalizedText(
                zhCN: "水元素最多，关键在彼此的真实感受、信任和沟通。",
                zhTW: "水元素最多，關鍵在彼此的真實感受、信任和溝通。",
                en: "Water leads here, so real feelings, trust, and honest talk drive the outcome."
            )
        case .air:
            elementInsight = LocalizedText(
                zhCN: "风元素最多，把事实理清、把话说明白，就能解开大半困惑。",
                zhTW: "風元素最多，把事實理清、把話說明白，就能解開大半困惑。",
                en: "Air leads here, so clear facts and open conversation cut through most of the confusion."
            )
        case .earth:
            elementInsight = LocalizedText(
                zhCN: "土元素最多，靠现实条件、踏实执行和耐心来拿结果。",
                zhTW: "土元素最多，靠現實條件、踏實執行和耐心來拿結果。",
                en: "Earth leads here, so practical resources, steady execution, and patience decide the result."
            )
        case .spirit:
            elementInsight = LocalizedText(
                zhCN: "这组牌主要指向一个人生方向上的选择，核心诉求值得认真看。",
                zhTW: "這組牌主要指向一個人生方向上的選擇，核心訴求值得認真看。",
                en: "These cards point to a choice about direction, so take your core need seriously."
            )
        }

        let majorRatio = Double(majorCount) / Double(total)
        let majorNote: LocalizedText
        if majorRatio >= 0.5 {
            majorNote = LocalizedText(
                zhCN: "大阿卡纳有 \(majorCount) 张（共 \(total) 张），这件事分量不轻，可能是个转折点。",
                zhTW: "大阿爾克那有 \(majorCount) 張（共 \(total) 張），這件事分量不輕，可能是個轉折點。",
                en: "\(majorCount) of \(total) cards are Major Arcana, so this is likely a turning point."
            )
        } else {
            majorNote = LocalizedText(
                zhCN: "大阿卡纳只有 \(majorCount) 张（共 \(total) 张），多是日常层面的牌，结果主要看你接下来怎么做。",
                zhTW: "大阿爾克那只有 \(majorCount) 張（共 \(total) 張），多是日常層面的牌，結果主要看你接下來怎麼做。",
                en: "Only \(majorCount) of \(total) cards are Major Arcana, so this is mostly everyday territory. What you do next matters most."
            )
        }

        let revNote: LocalizedText
        if reversedCount == 0 {
            revNote = LocalizedText(
                zhCN: "全部正位，局势比较明朗，顺着节奏推进就行。",
                zhTW: "全部正位，局勢比較明朗，順著節奏推進就行。",
                en: "All cards are upright, so things are fairly clear. Keep a steady pace."
            )
        } else if Double(reversedCount) / Double(total) > 0.5 {
            revNote = LocalizedText(
                zhCN: "逆位有 \(reversedCount) 张，先停下来理清卡点，别带着拧巴硬冲。",
                zhTW: "逆位有 \(reversedCount) 張，先停下來理清卡點，別帶著擰巴硬衝。",
                en: "\(reversedCount) reversed cards: untangle the sticking points before pushing."
            )
        } else {
            revNote = LocalizedText(
                zhCN: "正逆位都有（逆位 \(reversedCount) 张），一边推进一边修正细节最稳。",
                zhTW: "正逆位都有（逆位 \(reversedCount) 張），一邊推進一邊修正細節最穩。",
                en: "A mix of upright and reversed cards (\(reversedCount) reversed). Move forward while fixing details."
            )
        }

        return LocalizedText(
            zhCN: "\(elementInsight.zhCN) \(majorNote.zhCN) \(revNote.zhCN)",
            zhTW: "\(elementInsight.zhTW) \(majorNote.zhTW) \(revNote.zhTW)",
            en: "\(elementInsight.en) \(majorNote.en) \(revNote.en)"
        )
    }

    private static func buildActionGuidance(
        dominant: TarotElement,
        topic: ReadingTopic,
        reversedCount: Int,
        total: Int,
        resolvedPairs: [(DrawnCard, TarotCard)]
    ) -> LocalizedText {
        guard let (lastDrawn, lastCard) = resolvedPairs.last else {
            return LocalizedText(
                zhCN: "先抓最核心的一件事，踏实迈出第一步。",
                zhTW: "先抓最核心的一件事，踏實邁出第一步。",
                en: "Pick the one most important thing and take a first step."
            )
        }
        let anchorAdvice = lastCard.meaning(for: lastDrawn.orientation).advice
        if Double(reversedCount) / Double(total) > 0.5 {
            return LocalizedText(
                zhCN: "先把卡点理顺，再往前走：\(anchorAdvice.zhCN)",
                zhTW: "先把卡點理順，再往前走：\(anchorAdvice.zhTW)",
                en: "Sort out the sticking point first: \(anchorAdvice.en)"
            )
        } else {
            return LocalizedText(
                zhCN: "可以直接这样做：\(anchorAdvice.zhCN)",
                zhTW: "可以直接這樣做：\(anchorAdvice.zhTW)",
                en: "A direct next move: \(anchorAdvice.en)"
            )
        }
    }
}

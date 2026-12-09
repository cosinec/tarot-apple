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
                    zhCN: "抽到「\(nameCN)」正位，结论很明确：能成，条件站在你这边，可以果断推进。",
                    zhTW: "抽到「\(nameTW)」正位，結論很明確：能成，條件站在你這邊，可以果斷推進。",
                    en: "\(nameEN) Upright gives a clear Yes—conditions favor you, so move ahead decisively."
                )
            )
        case (.yes, false):
            return YesNoVerdict(
                answer: .neutral,
                confidence: 66,
                rationale: LocalizedText(
                    zhCN: "抽到「\(nameCN)」逆位，方向本身走得通，但准备或时机还差一口气，补齐细节再动更稳。",
                    zhTW: "抽到「\(nameTW)」逆位，方向本身走得通，但準備或時機還差一口氣，補齊細節再動更穩。",
                    en: "\(nameEN) Reversed leans viable, but timing or prep needs one quick fix before you commit."
                )
            )
        case (.no, true):
            return YesNoVerdict(
                answer: .no,
                confidence: 82,
                rationale: LocalizedText(
                    zhCN: "抽到「\(nameCN)」正位，眼下硬推阻力很大，及时踩刹车或换个做法反而能少踩坑。",
                    zhTW: "抽到「\(nameTW)」正位，眼下硬推阻力很大，及時踩剎車或換個做法反而能少踩坑。",
                    en: "\(nameEN) Upright says hold off—pushing now invites friction; pausing protects your footing."
                )
            )
        case (.no, false):
            return YesNoVerdict(
                answer: .neutral,
                confidence: 64,
                rationale: LocalizedText(
                    zhCN: "抽到「\(nameCN)」逆位，之前的死结正在松动，只要别重蹈旧坑就能迎来转机。",
                    zhTW: "抽到「\(nameTW)」逆位，之前的死結正在鬆動，只要別重蹈舊坑就能迎來轉機。",
                    en: "\(nameEN) Reversed shows old blocks loosening—avoid repeating past missteps and a path opens."
                )
            )
        case (.neutral, true):
            return YesNoVerdict(
                answer: .neutral,
                confidence: 72,
                rationale: LocalizedText(
                    zhCN: "抽到「\(nameCN)」正位，成败取决于你接下来的具体拿捏，把原则定清就能往好处走。",
                    zhTW: "抽到「\(nameTW)」正位，成敗取決於你接下來的具體拿捏，把原則定清就能往好處走。",
                    en: "\(nameEN) Upright puts the outcome in your hands—clear priorities tip this in your favor."
                )
            )
        case (.neutral, false):
            return YesNoVerdict(
                answer: .no,
                confidence: 70,
                rationale: LocalizedText(
                    zhCN: "抽到「\(nameCN)」逆位，目前信息还没看清或心里还在摇摆，先别急着拍板。",
                    zhTW: "抽到「\(nameTW)」逆位，目前資訊還沒看清或心裡還在搖擺，先別急著拍板。",
                    en: "\(nameEN) Reversed flags missing facts or mixed feelings—wait for clarity before deciding."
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
            zhCN: "\(elemCN)主导 · \(relCN)",
            zhTW: "\(elemTW)主導 · \(relTW)",
            en: "\(elemEN) Dominant · \(relEN)"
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
                zhCN: "这组牌火元素最重，重点就是别光想不做，主动出击才有突破。",
                zhTW: "這組牌火元素最重，重點就是別光想不做，主動出擊才有突破。",
                en: "Fire dominates this spread—taking bold, direct initiative matters more than waiting."
            )
        case .water:
            elementInsight = LocalizedText(
                zhCN: "这组牌水元素最重，关键在人的真实感受、信任度与情绪沟通。",
                zhTW: "這組牌水元素最重，關鍵在人的真實感受、信任度與情緒溝通。",
                en: "Water dominates—real feelings, mutual trust, and honest emotional rapport drive the outcome."
            )
        case .air:
            elementInsight = LocalizedText(
                zhCN: "这组牌风元素最重，把事实摆清、把话挑明就能解开大半困惑。",
                zhTW: "這組牌風元素最重，把事實擺清、把話挑明就能解開大半困惑。",
                en: "Air dominates—clear logic, candid conversation, and sorting facts cut straight through the fog."
            )
        case .earth:
            elementInsight = LocalizedText(
                zhCN: "这组牌土元素最重，拼的是现实条件、执行落地和稳扎稳打的耐心。",
                zhTW: "這組牌土元素最重，拼的是現實條件、執行落地和穩紮穩打的耐心。",
                en: "Earth dominates—practical resources, steady execution, and patience deliver real results."
            )
        case .spirit:
            elementInsight = LocalizedText(
                zhCN: "这组牌直指阶段性的大方向选择，值得你认真对待核心诉求。",
                zhTW: "這組牌直指階段性的大方向選擇，值得你認真對待核心訴求。",
                en: "Archetypal turning-point cards lead here, pointing to a meaningful life-direction choice."
            )
        }

        let majorRatio = Double(majorCount) / Double(total)
        let majorNote: LocalizedText
        if majorRatio >= 0.5 {
            majorNote = LocalizedText(
                zhCN: "大阿卡纳占比高（\(majorCount)/\(total)），说明这件事分量不轻，处在关键转折点上。",
                zhTW: "大阿爾克那佔比高（\(majorCount)/\(total)），說明這件事分量不輕，處在關鍵轉折點上。",
                en: "Major Arcana cards make up \(majorCount) of \(total) draws, marking an important turning point."
            )
        } else {
            majorNote = LocalizedText(
                zhCN: "牌面以日常行动牌为主（大阿卡纳 \(majorCount)/\(total)），结果完全可以通过你接下来的做法去改变。",
                zhTW: "牌面以日常行動牌為主（大阿爾克那 \(majorCount)/\(total)），結果完全可以透過你接下來的做法去改變。",
                en: "Everyday action cards dominate (\(majorCount)/\(total) Major Arcana), keeping control firmly in your hands."
            )
        }

        let revNote: LocalizedText
        if reversedCount == 0 {
            revNote = LocalizedText(
                zhCN: "全部正位，局势明朗，顺着节奏推进即可。",
                zhTW: "全部正位，局勢明朗，順著節奏推進即可。",
                en: "All cards are Upright—momentum is straightforward and ready to move."
            )
        } else if Double(reversedCount) / Double(total) > 0.5 {
            revNote = LocalizedText(
                zhCN: "逆位有 \(reversedCount) 张，提醒你先停下来理清卡点，别带着拧巴硬冲。",
                zhTW: "逆位有 \(reversedCount) 張，提醒你先停下來理清卡點，別帶著擰巴硬衝。",
                en: "With \(reversedCount) Reversed cards, clear internal friction first instead of forcing speed."
            )
        } else {
            revNote = LocalizedText(
                zhCN: "正逆位兼有（逆位 \(reversedCount) 张），一边推进一边修正细节最稳妥。",
                zhTW: "正逆位兼有（逆位 \(reversedCount) 張），一邊推進一邊修正細節最穩妥。",
                en: "A mix of Upright and \(reversedCount) Reversed cards favors advancing while fine-tuning details."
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
                en: "Pick the single most important step and act on it cleanly."
            )
        }
        let anchorAdvice = lastCard.meaning(for: lastDrawn.orientation).advice
        if Double(reversedCount) / Double(total) > 0.5 {
            return LocalizedText(
                zhCN: "先做减法、理顺卡点：\(anchorAdvice.zhCN)",
                zhTW: "先做減法、理順卡點：\(anchorAdvice.zhTW)",
                en: "Simplify and clear the knot first: \(anchorAdvice.en)"
            )
        } else {
            return LocalizedText(
                zhCN: "直接落地的做法：\(anchorAdvice.zhCN)",
                zhTW: "直接落地的做法：\(anchorAdvice.zhTW)",
                en: "Direct next move: \(anchorAdvice.en)"
            )
        }
    }
}

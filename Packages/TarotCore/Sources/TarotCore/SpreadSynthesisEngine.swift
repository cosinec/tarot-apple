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
                    zhCN: "「\(nameCN)」正位呈顺流扩张之象，宇宙为你亮起绿灯，果断推进胜算颇高。",
                    zhTW: "「\(nameTW)」正位呈順流擴張之象，宇宙為你亮起綠燈，果斷推進勝算頗高。",
                    en: "\(nameEN) Upright radiates affirmative momentum—conditions strongly favor moving ahead."
                )
            )
        case (.yes, false):
            return YesNoVerdict(
                answer: .neutral,
                confidence: 66,
                rationale: LocalizedText(
                    zhCN: "「\(nameCN)」逆位提示方向本质可行，但时机或准备尚差半步，微调细节后再出手更稳。",
                    zhTW: "「\(nameTW)」逆位提示方向本質可行，但時機或準備尚差半步，微調細節後再出手更穩。",
                    en: "\(nameEN) Reversed suggests underlying potential, provided you address minor timing or preparation gaps first."
                )
            )
        case (.no, true):
            return YesNoVerdict(
                answer: .no,
                confidence: 82,
                rationale: LocalizedText(
                    zhCN: "「\(nameCN)」正位提醒当前存在现实阻力或需要先行止损重构，暂缓强推反而是一种保护。",
                    zhTW: "「\(nameTW)」正位提醒當前存在現實阻力或需要先行止損重構，暫緩強推反而是一種保護。",
                    en: "\(nameEN) Upright counsels caution—pausing or restructuring protects you from avoidable friction."
                )
            )
        case (.no, false):
            return YesNoVerdict(
                answer: .neutral,
                confidence: 64,
                rationale: LocalizedText(
                    zhCN: "「\(nameCN)」逆位显示原本的困局正在松动消解，只要避开旧坑即可迎来转机。",
                    zhTW: "「\(nameTW)」逆位顯示原本的困局正在鬆動消解，只要避開舊坑即可迎來轉機。",
                    en: "\(nameEN) Reversed indicates old obstacles are loosening; a mindful pivot opens a viable path."
                )
            )
        case (.neutral, true):
            return YesNoVerdict(
                answer: .neutral,
                confidence: 72,
                rationale: LocalizedText(
                    zhCN: "「\(nameCN)」正位表明结果取决于你接下来的主动权衡，静心校准原则即可导引向好。",
                    zhTW: "「\(nameTW)」正位表明結果取決於你接下來的主動權衡，靜心校準原則即可導引向好。",
                    en: "\(nameEN) Upright places agency directly in your hands—conscious alignment tips the scale positively."
                )
            )
        case (.neutral, false):
            return YesNoVerdict(
                answer: .no,
                confidence: 70,
                rationale: LocalizedText(
                    zhCN: "「\(nameCN)」逆位提示信息尚未明朗或内心仍有拉扯，建议先静观其变，不宜仓促拍板。",
                    zhTW: "「\(nameTW)」逆位提示資訊尚未明朗或內心仍有拉扯，建議先靜觀其變，不宜倉促拍板。",
                    en: "\(nameEN) Reversed signals lingering ambiguity—wait for clearer facts before committing."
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
                zhCN: "牌面由炽热的火元素领航，行动欲、创造突破与自我主张是破题核心。",
                zhTW: "牌面由熾熱的火元素領航，行動欲、創造突破與自我主張是破題核心。",
                en: "Fiery willpower leads this spread, emphasizing creative courage, passion, and initiative."
            )
        case .water:
            elementInsight = LocalizedText(
                zhCN: "柔和深邃的水元素贯穿牌阵，情感流动、直觉共鸣与内在疗愈正发挥关键作用。",
                zhTW: "柔和深邃的水元素貫穿牌陣，情感流動、直覺共鳴與內在療癒正發揮關鍵作用。",
                en: "Deep water currents flow across the spread, highlighting emotional truth, empathy, and intuition."
            )
        case .air:
            elementInsight = LocalizedText(
                zhCN: "清朗的风元素占据主导，理性剖析、坦诚沟通与视角切换将为你拨开迷雾。",
                zhTW: "清朗的風元素佔據主導，理性剖析、坦誠溝通與視角切換將為你撥開迷霧。",
                en: "Clarifying air energy predominates, favoring lucid logic, candid dialogue, and fresh perspective."
            )
        case .earth:
            elementInsight = LocalizedText(
                zhCN: "沉稳的土元素奠定基调，脚踏实地的执行、资源经营与长期耐心将兑现丰盛。",
                zhTW: "沉穩的土元素奠定基調，腳踏實地的執行、資源經營與長期耐心將兌現豐盛。",
                en: "Grounded earth anchors the reading, rewarding tangible craft, patience, and steady stewardship."
            )
        case .spirit:
            elementInsight = LocalizedText(
                zhCN: "高维以太灵性能量汇聚，事件正触及人生阶段性的重要课题与精神觉醒。",
                zhTW: "高維以太靈性能量匯聚，事件正觸及人生階段性的重要課題與精神覺醒。",
                en: "Archetypal spirit energy converges, marking a meaningful milestone of higher alignment."
            )
        }

        let majorRatio = Double(majorCount) / Double(total)
        let majorNote: LocalizedText
        if majorRatio >= 0.5 {
            majorNote = LocalizedText(
                zhCN: "大阿卡纳占比颇高（\(majorCount)/\(total)），预示这并非日常琐事，而是带有成长转折意义的宏观节点。",
                zhTW: "大阿爾克那佔比頗高（\(majorCount)/\(total)），預示這並非日常瑣事，而是帶有成長轉折意義的宏觀節點。",
                en: "With \(majorCount) of \(total) cards from the Major Arcana, pivotal macro life themes are actively at work."
            )
        } else {
            majorNote = LocalizedText(
                zhCN: "牌阵以日常可塑能量为主（大阿卡纳 \(majorCount)/\(total)），主动权牢牢握在你具体的每日选择手中。",
                zhTW: "牌陣以日常可塑能量為主（大阿爾克那 \(majorCount)/\(total)），主動權牢牢握在你具體的每日選擇手中。",
                en: "Practical everyday agency dominates (\(majorCount)/\(total) Major Arcana), keeping the steering wheel firmly in your hands."
            )
        }

        let revNote: LocalizedText
        if reversedCount == 0 {
            revNote = LocalizedText(
                zhCN: "全阵皆为正位，能量外显顺畅，宜顺势而为。",
                zhTW: "全陣皆為正位，能量外顯順暢，宜順勢而為。",
                en: "All cards stand Upright, allowing energy to express outwardly with clear flow."
            )
        } else if Double(reversedCount) / Double(total) > 0.5 {
            revNote = LocalizedText(
                zhCN: "逆位牌较多（\(reversedCount)张），提示能量正转向内在沉淀与旧模式修正，先向内梳理再向外发力事半功倍。",
                zhTW: "逆位牌較多（\(reversedCount)張），提示能量正轉向內在沉澱與舊模式修正，先向內梳理再向外發力事半功倍。",
                en: "Multiple Reversed cards (\(reversedCount)) invite inward reflection and gentle recalibration before pushing outward."
            )
        } else {
            revNote = LocalizedText(
                zhCN: "正逆位交织（逆位 \(reversedCount) 张），外在推进与内在复盘同步并行最为稳妥。",
                zhTW: "正逆位交織（逆位 \(reversedCount) 張），外在推進與內在復盤同步並行最為穩妥。",
                en: "Balanced Upright and Reversed cards (\(reversedCount) reversed) blend external progress with mindful introspection."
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
                zhCN: "保持澄明觉察，迈出温和而笃定的一步。",
                zhTW: "保持澄明覺察，邁出溫和而篤定的一步。",
                en: "Stay centered and take one mindful, grounded step."
            )
        }
        let anchorAdvice = lastCard.meaning(for: lastDrawn.orientation).advice
        let topicCN = topic.localizedName.zhCN
        let topicTW = topic.localizedName.zhTW
        let topicEN = topic.localizedName.en.lowercased()

        let cadencePrefix: LocalizedText
        if Double(reversedCount) / Double(total) > 0.5 {
            cadencePrefix = LocalizedText(
                zhCN: "围绕「\(topicCN)」，建议先做减法与内在校准：",
                zhTW: "圍繞「\(topicTW)」，建議先做減法與內在校準：",
                en: "For your \(topicEN) focus, simplify and realign inwardly first: "
            )
        } else {
            cadencePrefix = LocalizedText(
                zhCN: "围绕「\(topicCN)」，顺应\(dominant.localizedName.zhCN)落地行动：",
                zhTW: "圍繞「\(topicTW)」，順應\(dominant.localizedName.zhTW)落地行動：",
                en: "For your \(topicEN) focus, channel \(dominant.localizedName.en.lowercased()) into action: "
            )
        }

        return LocalizedText(
            zhCN: "\(cadencePrefix.zhCN)\(anchorAdvice.zhCN)",
            zhTW: "\(cadencePrefix.zhTW)\(anchorAdvice.zhTW)",
            en: "\(cadencePrefix.en)\(anchorAdvice.en)"
        )
    }
}

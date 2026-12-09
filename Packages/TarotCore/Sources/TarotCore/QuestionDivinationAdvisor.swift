import Foundation
import TarotKit

/// Preset real-life question chip for zero-experience users, grouped by life topic.
public struct PresetQuestionTemplate: Codable, Sendable, Equatable, Identifiable {
    public let id: String
    public let topic: ReadingTopic
    public let tag: LocalizedText
    public let question: LocalizedText
    public let recommendedDepth: ReadingDepthMode

    public init(
        id: String,
        topic: ReadingTopic,
        tag: LocalizedText,
        question: LocalizedText,
        recommendedDepth: ReadingDepthMode
    ) {
        self.id = id
        self.topic = topic
        self.tag = tag
        self.question = question
        self.recommendedDepth = recommendedDepth
    }
}

/// Smart reading plan matching a user's natural-language question & topic to an optimal draw mode.
public struct SmartReadingPlan: Sendable, Equatable {
    public let recommendedDepth: ReadingDepthMode
    public let effectiveDepth: ReadingDepthMode
    public let spread: TarotSpread
    public let plainModeTitle: LocalizedText
    public let matchReason: LocalizedText
    public let isPolarQuestion: Bool
    public let isTwoChoiceQuestion: Bool

    public init(
        recommendedDepth: ReadingDepthMode,
        effectiveDepth: ReadingDepthMode,
        spread: TarotSpread,
        plainModeTitle: LocalizedText,
        matchReason: LocalizedText,
        isPolarQuestion: Bool,
        isTwoChoiceQuestion: Bool
    ) {
        self.recommendedDepth = recommendedDepth
        self.effectiveDepth = effectiveDepth
        self.spread = spread
        self.plainModeTitle = plainModeTitle
        self.matchReason = matchReason
        self.isPolarQuestion = isPolarQuestion
        self.isTwoChoiceQuestion = isTwoChoiceQuestion
    }
}

/// Question-first divination planner and zero-jargon answer synthesizer designed for users with zero Tarot background.
public enum QuestionDivinationAdvisor {

    // MARK: - 1. Everyday Question Templates per Topic

    public static func presetQuestions(for topic: ReadingTopic) -> [PresetQuestionTemplate] {
        switch topic {
        case .general:
            return [
                PresetQuestionTemplate(
                    id: "general_0",
                    topic: .general,
                    tag: LocalizedText(zhCN: "是非速答", zhTW: "是非速答", en: "Quick Verdict"),
                    question: LocalizedText(
                        zhCN: "我心里挂念的这件事，接下来会顺利解决吗？",
                        zhTW: "我心裡掛念的這件事，接下來會順利解決嗎？",
                        en: "Will the matter weighing on my mind work out smoothly?"
                    ),
                    recommendedDepth: .quickOne
                ),
                PresetQuestionTemplate(
                    id: "general_1",
                    topic: .general,
                    tag: LocalizedText(zhCN: "来龙去脉", zhTW: "來龍去脈", en: "Full Picture"),
                    question: LocalizedText(
                        zhCN: "最近我最需要把握的转机和留意的盲点是什么？",
                        zhTW: "最近我最需要把握的轉機和留意的盲點是什麼？",
                        en: "What key opportunity and blind spot should I focus on right now?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "general_2",
                    topic: .general,
                    tag: LocalizedText(zhCN: "近期突破", zhTW: "近期突破", en: "Next Month"),
                    question: LocalizedText(
                        zhCN: "接下来一个月，我把精力放在哪里最容易迎来好结果？",
                        zhTW: "接下來一個月，我把精力放在哪裡最容易迎來好結果？",
                        en: "Where should I focus my energy this coming month for the best breakthrough?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "general_3",
                    topic: .general,
                    tag: LocalizedText(zhCN: "当下提醒", zhTW: "當下提醒", en: "Right Now"),
                    question: LocalizedText(
                        zhCN: "关于我眼前的处境，此刻最重要的一句提醒是什么？",
                        zhTW: "關於我眼前的處境，此刻最重要的一句提醒是什麼？",
                        en: "What is the single most important reminder for my current situation?"
                    ),
                    recommendedDepth: .quickOne
                ),
            ]

        case .love:
            return [
                PresetQuestionTemplate(
                    id: "love_0",
                    topic: .love,
                    tag: LocalizedText(zhCN: "双方心意", zhTW: "雙方心意", en: "Their Feelings"),
                    question: LocalizedText(
                        zhCN: "TA内心深处是怎么看待我的？我们之间真正的卡点是什么？",
                        zhTW: "TA內心深處是怎麼看待我的？我們之間真正的卡點是什麼？",
                        en: "How do they truly feel about me inside, and what is our real block?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "love_1",
                    topic: .love,
                    tag: LocalizedText(zhCN: "关系走向", zhTW: "關係走向", en: "Future Trend"),
                    question: LocalizedText(
                        zhCN: "我们这段关系接下来的真实走向如何，能更进一步吗？",
                        zhTW: "我們這段關係接下來的真實走向如何，能更進一步嗎？",
                        en: "Where is our connection heading next—can it grow closer?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "love_2",
                    topic: .love,
                    tag: LocalizedText(zhCN: "主动或观望", zhTW: "主動或觀望", en: "Act or Wait"),
                    question: LocalizedText(
                        zhCN: "我现在该主动联系推进一步，还是先保持距离观察？",
                        zhTW: "我現在該主動聯繫推進一步，還是先保持距離觀察？",
                        en: "Should I reach out proactively right now, or give space and observe?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "love_3",
                    topic: .love,
                    tag: LocalizedText(zhCN: "正缘桃花", zhTW: "正緣桃花", en: "New Romance"),
                    question: LocalizedText(
                        zhCN: "近期我身边会出现值得认真把握的感情机会吗？",
                        zhTW: "近期我身邊會出現值得認真把握的感情機會嗎？",
                        en: "Will a genuine, worthwhile romantic opportunity enter my life soon?"
                    ),
                    recommendedDepth: .quickOne
                ),
            ]

        case .career:
            return [
                PresetQuestionTemplate(
                    id: "career_0",
                    topic: .career,
                    tag: LocalizedText(zhCN: "结果直断", zhTW: "結果直斷", en: "Outcome Verdict"),
                    question: LocalizedText(
                        zhCN: "我正在准备的面试/考试/核心项目，能拿到理想结果吗？",
                        zhTW: "我正在準備的面試/考試/核心項目，能拿到理想結果嗎？",
                        en: "Will the interview, exam, or key project I'm working on succeed?"
                    ),
                    recommendedDepth: .quickOne
                ),
                PresetQuestionTemplate(
                    id: "career_1",
                    topic: .career,
                    tag: LocalizedText(zhCN: "瓶颈破局", zhTW: "瓶頸破局", en: "Breakthrough"),
                    question: LocalizedText(
                        zhCN: "当前工作或学业卡在瓶颈，问题根源在哪、该怎么破局？",
                        zhTW: "當前工作或學業卡在瓶頸，問題根源在哪、該怎麼破局？",
                        en: "Why am I hitting a plateau at work or study, and how do I break through?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "career_2",
                    topic: .career,
                    tag: LocalizedText(zhCN: "跳槽或留守", zhTW: "跳槽或留守", en: "Switch or Stay"),
                    question: LocalizedText(
                        zhCN: "去尝试新的工作机会还是留在现有岗位，哪条路发展更好？",
                        zhTW: "去嘗試新的工作機會還是留在現有崗位，哪條路發展更好？",
                        en: "Pursuing a new career move vs. staying in my current role—which leads further?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "career_3",
                    topic: .career,
                    tag: LocalizedText(zhCN: "发展方向", zhTW: "發展方向", en: "Career Focus"),
                    question: LocalizedText(
                        zhCN: "接下来三个月，我在职场上最该抓住的核心关键是什么？",
                        zhTW: "接下來三個月，我在職場上最該抓住的核心關鍵是什麼？",
                        en: "What decisive priority will move my career forward over the next three months?"
                    ),
                    recommendedDepth: .storyThree
                ),
            ]

        case .wealth:
            return [
                PresetQuestionTemplate(
                    id: "wealth_0",
                    topic: .wealth,
                    tag: LocalizedText(zhCN: "投入评估", zhTW: "投入評估", en: "Worth It?"),
                    question: LocalizedText(
                        zhCN: "目前考虑的这笔投入、合作或大额支出，值得现在推进吗？",
                        zhTW: "目前考慮的這筆投入、合作或大額支出，值得現在推進嗎？",
                        en: "Is this financial investment, partnership, or major expense worth moving ahead with now?"
                    ),
                    recommendedDepth: .quickOne
                ),
                PresetQuestionTemplate(
                    id: "wealth_1",
                    topic: .wealth,
                    tag: LocalizedText(zhCN: "财运走势", zhTW: "財運走勢", en: "Money Flow"),
                    question: LocalizedText(
                        zhCN: "近期我的财运整体走势如何？有什么增收机会或破财隐患？",
                        zhTW: "近期我的財運整體走勢如何？有什麼增收機會或破財隱患？",
                        en: "How are my finances trending soon, and what income opportunity or risk stands out?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "wealth_2",
                    topic: .wealth,
                    tag: LocalizedText(zhCN: "路径对比", zhTW: "路徑對比", en: "Two Options"),
                    question: LocalizedText(
                        zhCN: "现阶段我是该稳健守成储蓄，还是开拓新的副业/合作渠道？",
                        zhTW: "現階段我是該穩健守成儲蓄，還是開拓新的副業/合作渠道？",
                        en: "Should I focus on conservative saving right now, or launch a new side income channel?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "wealth_3",
                    topic: .wealth,
                    tag: LocalizedText(zhCN: "改善卡点", zhTW: "改善卡點", en: "Unblock"),
                    question: LocalizedText(
                        zhCN: "怎样调整财务规划，才能最快缓解压力、让收入更稳？",
                        zhTW: "怎樣調整財務規劃，才能最快緩解壓力、讓收入更穩？",
                        en: "What practical adjustment will best ease financial pressure and stabilize my income?"
                    ),
                    recommendedDepth: .storyThree
                ),
            ]

        case .decision:
            return [
                PresetQuestionTemplate(
                    id: "decision_0",
                    topic: .decision,
                    tag: LocalizedText(zhCN: "A / B 对比", zhTW: "A / B 對比", en: "Option A vs B"),
                    question: LocalizedText(
                        zhCN: "我心里纠结的方案 A 和方案 B，选哪一条路长远更适合我？",
                        zhTW: "我心裡糾結的方案 A 和方案 B，選哪一條路長遠更適合我？",
                        en: "Between Option A and Option B on my mind, which path suits me better long-term?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "decision_1",
                    topic: .decision,
                    tag: LocalizedText(zhCN: "进退取舍", zhTW: "進退取捨", en: "Push or Pause"),
                    question: LocalizedText(
                        zhCN: "面对眼前的事，我是该果断出手推进，还是暂缓等待时机？",
                        zhTW: "面對眼前的事，我是該果斷出手推進，還是暫緩等待時機？",
                        en: "For what lies ahead, should I take decisive action now or pause for better timing?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "decision_2",
                    topic: .decision,
                    tag: LocalizedText(zhCN: "坚持或放手", zhTW: "堅持或放手", en: "Hold or Release"),
                    question: LocalizedText(
                        zhCN: "这件事/这段关系，我是该继续坚持投入，还是及时放手止损？",
                        zhTW: "這件事/這段關係，我是該繼續堅持投入，還是及時放手止損？",
                        en: "Should I keep investing in this situation, or step back and let go cleanly?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "decision_3",
                    topic: .decision,
                    tag: LocalizedText(zhCN: "直觉定夺", zhTW: "直覺定奪", en: "Yes or No"),
                    question: LocalizedText(
                        zhCN: "如果我现在顺着内心做出改变，结果会比维持现状更好吗？",
                        zhTW: "如果我現在順著內心做出改變，結果會比維持現狀更好嗎？",
                        en: "If I follow my gut and make this change now, will it turn out better than staying put?"
                    ),
                    recommendedDepth: .quickOne
                ),
            ]

        case .growth:
            return [
                PresetQuestionTemplate(
                    id: "growth_0",
                    topic: .growth,
                    tag: LocalizedText(zhCN: "缓解内耗", zhTW: "緩解內耗", en: "Stop Overthinking"),
                    question: LocalizedText(
                        zhCN: "我最近为什么总是容易焦虑内耗？该如何快速找回平静与能量？",
                        zhTW: "我最近為什麼總是容易焦慮內耗？該如何快速找回平靜與能量？",
                        en: "Why have I felt drained or anxious lately, and how can I restore inner calm?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "growth_1",
                    topic: .growth,
                    tag: LocalizedText(zhCN: "看清课题", zhTW: "看清課題", en: "Hidden Lesson"),
                    question: LocalizedText(
                        zhCN: "当下让我纠结困扰的处境，背后其实在提醒我看清什么？",
                        zhTW: "當下讓我糾結困擾的處境，背後其實在提醒我看清什麼？",
                        en: "What deeper truth is my current struggle trying to help me see clearly?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "growth_2",
                    topic: .growth,
                    tag: LocalizedText(zhCN: "内在优势", zhTW: "內在優勢", en: "Hidden Strength"),
                    question: LocalizedText(
                        zhCN: "现在的我身上，有什么被自己忽略的关键优势可以拿来破局？",
                        zhTW: "現在的我身上，有什麼被自己忽略的關鍵優勢可以拿來破局？",
                        en: "What overlooked strength within me right now can unlock my situation?"
                    ),
                    recommendedDepth: .quickOne
                ),
                PresetQuestionTemplate(
                    id: "growth_3",
                    topic: .growth,
                    tag: LocalizedText(zhCN: "身心校准", zhTW: "身心校準", en: "Realign"),
                    question: LocalizedText(
                        zhCN: "在想法、现实行动和内心真正渴望之间，我该如何重新对齐？",
                        zhTW: "在想法、現實行動和內心真正渴望之間，我該如何重新對齊？",
                        en: "How can I realign my thoughts, daily actions, and what my heart truly wants?"
                    ),
                    recommendedDepth: .storyThree
                ),
            ]
        }
    }

    // MARK: - 2. Topic-Ordered Spreads for Classic Spread Explorer

    public static func recommendedSpreads(for topic: ReadingTopic) -> [TarotSpread] {
        let priorityIds: [SpreadId]
        switch topic {
        case .general:
            priorityIds = [.yesNo, .threeTime, .daily, .twoPaths, .threeMindBodySpirit, .loveVenus, .celticCross]
        case .love:
            priorityIds = [.loveVenus, .threeTime, .yesNo, .twoPaths, .threeMindBodySpirit, .daily, .celticCross]
        case .career:
            priorityIds = [.threeTime, .twoPaths, .yesNo, .celticCross, .threeMindBodySpirit, .daily, .loveVenus]
        case .wealth:
            priorityIds = [.yesNo, .threeTime, .twoPaths, .celticCross, .daily, .threeMindBodySpirit, .loveVenus]
        case .decision:
            priorityIds = [.twoPaths, .yesNo, .threeTime, .celticCross, .threeMindBodySpirit, .loveVenus, .daily]
        case .growth:
            priorityIds = [.threeMindBodySpirit, .daily, .threeTime, .twoPaths, .yesNo, .celticCross, .loveVenus]
        }
        return priorityIds.map { TarotSpreadsRegistry.spread(for: $0) }
    }

    // MARK: - 3. Natural-Language Question Intent & Reading Mode Matcher

    public static func recommendReadingPlan(
        question: String,
        topic: ReadingTopic,
        preferredDepth: ReadingDepthMode? = nil
    ) -> SmartReadingPlan {
        let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
        let lowered = trimmed.lowercased()

        let twoChoiceTokens = [
            "还是", "還是", "或者", "二选一", "二選一", "选哪", "選哪", "哪条路", "哪條路",
            "方案a", "方案 a", "去留", "跳槽或", "坚持还是", "堅持還是",
            " or ", " vs ", "versus", "option a", "path a", "stay or", "which path",
        ]
        let hasTwoChoiceSignal = topic == .decision || twoChoiceTokens.contains { lowered.contains($0) }

        let openInterrogativeTokens = [
            "什么", "什麼", "怎么", "怎麼", "如何", "哪里", "哪裡", "为什么", "為什麼", "何时", "何時", "多久",
            "what ", "how ", "why ", "where ", "when ", "which ",
        ]
        let hasOpenInterrogative = openInterrogativeTokens.contains { lowered.contains($0) }

        let polarTokens = [
            "该不该", "該不該", "能不能", "会不会", "會不會", "可不可以", "是不是",
            "有没有", "有沒有", "能否", "可否", "是否", "好不好",
            "will i", "will it", "will the", "will a ", "should i", "can i", "can it", "is it", "is this", "am i", "do they", "does ",
        ]
        let endsWithMaParticle = !hasOpenInterrogative && (
            lowered.hasSuffix("吗") || lowered.hasSuffix("吗？") || lowered.hasSuffix("吗?")
                || lowered.hasSuffix("嗎") || lowered.hasSuffix("嗎？") || lowered.hasSuffix("嗎?")
        )
        let startsWithEnglishPolarVerb = !hasOpenInterrogative && (
            lowered.hasPrefix("will ") || lowered.hasPrefix("should ") || lowered.hasPrefix("can ")
                || lowered.hasPrefix("is ") || lowered.hasPrefix("are ") || lowered.hasPrefix("does ")
                || lowered.hasPrefix("do ") || lowered.hasPrefix("would ")
        )
        let hasPolarSignal = !hasTwoChoiceSignal && (
            endsWithMaParticle
                || startsWithEnglishPolarVerb
                || polarTokens.contains { lowered.contains($0) }
        )

        let partnerHeartTokens = [
            "对方", "對方", "ta", "他", "她", "心意", "怎么看我", "怎麼看我",
            "喜欢", "喜歡", "爱我", "愛我", "复合", "復合", "卡点", "卡點",
            "feel about", "their heart", "partner", "crush", "relationship block",
        ]
        let hasPartnerSignal = topic == .love && partnerHeartTokens.contains { lowered.contains($0) }

        let autoDepth: ReadingDepthMode
        if hasTwoChoiceSignal || hasPartnerSignal {
            autoDepth = .deepFive
        } else if hasPolarSignal {
            autoDepth = .quickOne
        } else {
            autoDepth = .storyThree
        }

        let effectiveDepth = preferredDepth ?? autoDepth
        let spread: TarotSpread
        let plainModeTitle: LocalizedText
        let matchReason: LocalizedText

        switch effectiveDepth {
        case .quickOne:
            spread = trimmed.isEmpty && topic == .general && !hasPolarSignal
                ? TarotSpreadsRegistry.dailySpread
                : TarotSpreadsRegistry.yesNoSpread
            plainModeTitle = LocalizedText(
                zhCN: "1张速答 · 点 1 张牌直接给结论",
                zhTW: "1張速答 · 點 1 張牌直接給結論",
                en: "1-Card Quick Verdict · Immediate conclusion"
            )
            matchReason = hasPolarSignal
                ? LocalizedText(
                    zhCN: "是非题抽 1 张牌最准：直接告诉你能不能成、关键卡在哪。",
                    zhTW: "是非題抽 1 張牌最準：直接告訴你能不能成、關鍵卡在哪。",
                    en: "Yes/No question detected—1 card gives the clearest verdict and key condition."
                )
                : LocalizedText(
                    zhCN: "不用懂牌阵，点 1 张牌直接看重点结论和最该做的一步。",
                    zhTW: "不用懂牌陣，點 1 張牌直接看重點結論和最該做的一步。",
                    en: "Tap 1 card for a plain-spoken conclusion and your best next move."
                )

        case .storyThree:
            if topic == .growth {
                spread = TarotSpreadsRegistry.threeMindBodySpiritSpread
                plainModeTitle = LocalizedText(
                    zhCN: "3张解内耗 · 纠结的事 × 实际动作 × 真实想法",
                    zhTW: "3張解內耗 · 糾結的事 × 實際動作 × 真實想法",
                    en: "3-Card Clarity · Mental Knot × Real Action × True Desire"
                )
                matchReason = LocalizedText(
                    zhCN: "分 3 步拆开脑子瞎想的、现实该干的、心里真正要的，不再原地打转。",
                    zhTW: "分 3 步拆開腦子瞎想的、現實該幹的、心裡真正要的，不再原地打轉。",
                    en: "Separates overthinking, concrete action, and your true priority in 3 quick draws."
                )
            } else {
                spread = TarotSpreadsRegistry.threeTimeSpread
                plainModeTitle = LocalizedText(
                    zhCN: "3张看全局 · 起因 × 眼下关键 × 最终结果",
                    zhTW: "3張看全局 · 起因 × 眼下關鍵 × 最終結果",
                    en: "3-Card Storyline · Cause × Key Now × Outcome"
                )
                matchReason = LocalizedText(
                    zhCN: "3 道小题依次翻牌：看清怎么走到这一步、现在抓哪件事、最后结果如何。",
                    zhTW: "3 道小題依次翻牌：看清怎麼走到這一步、現在抓哪件事、最後結果如何。",
                    en: "3 guided draws reveal how it started, what lever matters now, and where it lands."
                )
            }

        case .deepFive:
            if topic == .love && !hasTwoChoiceSignal {
                spread = TarotSpreadsRegistry.loveVenusSpread
                plainModeTitle = LocalizedText(
                    zhCN: "5张看关系 · 你 × TA 的真心 × 卡点与走向",
                    zhTW: "5張看關係 · 你 × TA 的真心 × 卡點與走向",
                    en: "5-Card Relationship · You × Them × Block & Future"
                )
                matchReason = LocalizedText(
                    zhCN: "5 道小题把你的状态、TA 的真实想法、两人卡点和后续结局一次摊开。",
                    zhTW: "5 道小題把你的狀態、TA 的真實想法、兩人卡點和後續結局一次攤開。",
                    en: "5 draws lay out your side, their true view, main block, and relationship outcome."
                )
            } else {
                spread = TarotSpreadsRegistry.twoPathsSpread
                plainModeTitle = LocalizedText(
                    zhCN: "5张二选一 · 方案 A 和方案 B 直接比得失",
                    zhTW: "5張二選一 · 方案 A 和方案 B 直接比得失",
                    en: "5-Card A vs. B · Side-by-Side Comparison"
                )
                matchReason = hasTwoChoiceSignal
                    ? LocalizedText(
                        zhCN: "你在两条路之间纠结，5 张牌直接对比选 A 和选 B 的过程体验与最终结果。",
                        zhTW: "你在兩條路之間糾結，5 張牌直接對比選 A 和選 B 的過程體驗與最終結果。",
                        en: "Compares walking Option A vs. Option B side by side—process and final result."
                    )
                    : LocalizedText(
                        zhCN: "直接对比「主动推进（选 A）」和「稳守观望（选 B）」两条路的真实结果。",
                        zhTW: "直接對比「主動推進（選 A）」和「穩守觀望（選 B）」兩條路的真實結果。",
                        en: "Contrasts pushing ahead (Option A) vs. holding steady (Option B)."
                    )
            }
        }

        return SmartReadingPlan(
            recommendedDepth: autoDepth,
            effectiveDepth: effectiveDepth,
            spread: spread,
            plainModeTitle: plainModeTitle,
            matchReason: matchReason,
            isPolarQuestion: hasPolarSignal,
            isTwoChoiceQuestion: hasTwoChoiceSignal
        )
    }

    // MARK: - 4. Question-Anchored Plain-Language Answer Synthesis

    public static func buildQuestionAnswer(
        question: String,
        spread: TarotSpread,
        topic: ReadingTopic,
        drawnCards: [DrawnCard],
        energyScore: Int,
        dominantElement: TarotElement,
        yesNoVerdict: YesNoVerdict?,
        catalog: [String: TarotCard] = TarotDeckCatalog.cardsById
    ) -> QuestionReadingAnswer {
        let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
        let displayQuestion = resolveDisplayQuestion(trimmed: trimmed, topic: topic)

        let pairs: [(DrawnCard, TarotCard)] = drawnCards.compactMap { drawn in
            guard let card = catalog[drawn.cardId] else { return nil }
            return (drawn, card)
        }

        guard let firstPair = pairs.first, let lastPair = pairs.last else {
            let empty = LocalizedText(
                zhCN: "请先完成抽牌以获取针对该问题的解答。",
                zhTW: "請先完成抽牌以獲取針對該問題的解答。",
                en: "Complete your card draw to receive a personalized answer."
            )
            return QuestionReadingAnswer(
                displayQuestion: displayQuestion,
                conclusionBadge: LocalizedText(zhCN: "等待翻牌", zhTW: "等待翻牌", en: "Awaiting Draw"),
                tone: .conditional,
                confidencePercent: 70,
                directAnswer: empty,
                plainBreakdown: empty,
                actionSteps: [empty],
                watchOut: empty,
                timingHint: empty
            )
        }

        let slotInsights = buildSlotInsights(spread: spread, topic: topic, pairs: pairs)
        let timingHint = buildTimingHint(
            dominant: dominantElement,
            reversedCount: pairs.filter { $0.0.orientation == .reversed }.count,
            total: pairs.count
        )
        let watchOut = buildWatchOut(spread: spread, topic: topic, pairs: pairs)
        let actionSteps = buildActionSteps(topic: topic, pairs: pairs)

        // Specialized Two-Path A vs B decision synthesis
        if spread.id == .twoPaths && pairs.count >= 5 {
            return buildTwoPathsQuestionAnswer(
                displayQuestion: displayQuestion,
                topic: topic,
                pairs: pairs,
                slotInsights: slotInsights,
                actionSteps: actionSteps,
                watchOut: watchOut,
                timingHint: timingHint
            )
        }

        // Compute tone, conclusion badge, and confidence
        let (tone, badge, confidence) = evaluateOverallConclusion(
            spread: spread,
            pairs: pairs,
            energyScore: energyScore,
            yesNoVerdict: yesNoVerdict
        )

        let directAnswer = composeDirectAnswer(
            displayQuestion: displayQuestion,
            hasCustomQuestion: !trimmed.isEmpty,
            spread: spread,
            topic: topic,
            tone: tone,
            firstPair: firstPair,
            lastPair: lastPair,
            pairs: pairs,
            yesNoVerdict: yesNoVerdict
        )

        let plainBreakdown = composePlainBreakdown(
            spread: spread,
            topic: topic,
            pairs: pairs
        )

        return QuestionReadingAnswer(
            displayQuestion: displayQuestion,
            conclusionBadge: badge,
            tone: tone,
            confidencePercent: confidence,
            directAnswer: directAnswer,
            plainBreakdown: plainBreakdown,
            actionSteps: actionSteps,
            watchOut: watchOut,
            timingHint: timingHint,
            twoPathComparison: nil,
            slotInsights: slotInsights
        )
    }

    // MARK: - Private Synthesis Helpers

    private static func resolveDisplayQuestion(trimmed: String, topic: ReadingTopic) -> LocalizedText {
        if !trimmed.isEmpty {
            return LocalizedText(zhCN: trimmed, zhTW: trimmed, en: trimmed)
        }
        switch topic {
        case .general:
            return LocalizedText(
                zhCN: "近期重点与破局方向",
                zhTW: "近期重點與破局方向",
                en: "Current Priority & Best Direction"
            )
        case .love:
            return LocalizedText(
                zhCN: "这段关系的真实状态与走向",
                zhTW: "這段關係的真實狀態與走向",
                en: "True Relationship State & Next Trend"
            )
        case .career:
            return LocalizedText(
                zhCN: "事业/学业眼下关键与结果",
                zhTW: "事業/學業眼下關鍵與結果",
                en: "Career & Study Key Lever & Outcome"
            )
        case .wealth:
            return LocalizedText(
                zhCN: "近期财运机会与避坑重点",
                zhTW: "近期財運機會與避坑重點",
                en: "Financial Opportunity & Risk Check"
            )
        case .decision:
            return LocalizedText(
                zhCN: "两条路对比与选哪边更划算",
                zhTW: "兩條路對比與選哪邊更划算",
                en: "Option A vs. B — Which Fits Better"
            )
        case .growth:
            return LocalizedText(
                zhCN: "解开内耗与下一步行动重点",
                zhTW: "解開內耗與下一步行動重點",
                en: "Clearing Mental Noise & Next Step"
            )
        }
    }

    private static func cardFavorableScore(drawn: DrawnCard, card: TarotCard) -> Int {
        var score = 70
        switch (card.yesNoPolarity, drawn.orientation) {
        case (.yes, .upright): score += 18
        case (.yes, .reversed): score += 3
        case (.neutral, .upright): score += 8
        case (.neutral, .reversed): score -= 6
        case (.no, .upright): score -= 12
        case (.no, .reversed): score -= 2
        }
        if card.arcana == .major {
            score += (drawn.orientation == .upright) ? 4 : 0
        }
        return min(96, max(48, score))
    }

    private static func evaluateOverallConclusion(
        spread: TarotSpread,
        pairs: [(DrawnCard, TarotCard)],
        energyScore: Int,
        yesNoVerdict: YesNoVerdict?
    ) -> (QuestionAnswerTone, LocalizedText, Int) {
        if let verdict = yesNoVerdict {
            switch verdict.answer {
            case .yes:
                return (
                    .favorable,
                    LocalizedText(
                        zhCN: "能成 · 可以果断推进",
                        zhTW: "能成 · 可以果斷推進",
                        en: "Yes · Green Light to Move"
                    ),
                    verdict.confidence
                )
            case .neutral:
                return (
                    .conditional,
                    LocalizedText(
                        zhCN: "有戏 · 补齐关键条件就能成",
                        zhTW: "有戲 · 補齊關鍵條件就能成",
                        en: "Viable · Fix One Detail First"
                    ),
                    verdict.confidence
                )
            case .no:
                return (
                    .cautious,
                    LocalizedText(
                        zhCN: "先缓一缓 · 硬推容易踩坑",
                        zhTW: "先緩一緩 · 硬推容易踩坑",
                        en: "Hold Off · Avoid Forcing Now"
                    ),
                    verdict.confidence
                )
            }
        }

        // Weight the outcome/culmination card slightly higher than earlier background cards
        var weightedTotal = 0
        var weightSum = 0
        for (idx, pair) in pairs.enumerated() {
            let weight = (idx == pairs.count - 1) ? 3 : 2
            weightedTotal += cardFavorableScore(drawn: pair.0, card: pair.1) * weight
            weightSum += weight
        }
        let avg = weightSum > 0 ? (weightedTotal / weightSum) : energyScore
        let blended = min(95, max(54, (avg + energyScore) / 2))

        if blended >= 78 {
            return (
                .favorable,
                LocalizedText(
                    zhCN: "势头很好 · 顺着推进胜算大",
                    zhTW: "勢頭很好 · 順著推進勝算大",
                    en: "Strong Momentum · Push Ahead"
                ),
                blended
            )
        } else if blended >= 66 {
            return (
                .conditional,
                LocalizedText(
                    zhCN: "有机会 · 抓准关键一步就能翻盘",
                    zhTW: "有機會 · 抓準關鍵一步就能翻盤",
                    en: "Open Window · Your Move Decides It"
                ),
                blended
            )
        } else {
            return (
                .cautious,
                LocalizedText(
                    zhCN: "先稳住 · 解开眼前卡点再动",
                    zhTW: "先穩住 · 解開眼前卡點再動",
                    en: "Steady First · Clear the Main Block"
                ),
                blended
            )
        }
    }

    private static func composeDirectAnswer(
        displayQuestion: LocalizedText,
        hasCustomQuestion: Bool,
        spread: TarotSpread,
        topic: ReadingTopic,
        tone: QuestionAnswerTone,
        firstPair: (DrawnCard, TarotCard),
        lastPair: (DrawnCard, TarotCard),
        pairs: [(DrawnCard, TarotCard)],
        yesNoVerdict: YesNoVerdict?
    ) -> LocalizedText {
        let outcomeCard = lastPair.1
        let outcomeOrient = lastPair.0.orientation
        let outcomeMeaning = outcomeCard.meaning(for: outcomeOrient).focusText(for: topic)
        let outcomeAdvice = outcomeCard.meaning(for: outcomeOrient).advice

        let outNameCN = "\(outcomeCard.name.zhCN)（\(outcomeOrient.localizedName.zhCN)）"
        let outNameTW = "\(outcomeCard.name.zhTW)（\(outcomeOrient.localizedName.zhTW)）"
        let outNameEN = "\(outcomeCard.name.en) (\(outcomeOrient.localizedName.en))"

        if let verdict = yesNoVerdict, pairs.count == 1 {
            return LocalizedText(
                zhCN: "\(verdict.rationale.zhCN) 核心原因：\(outcomeMeaning.zhCN) 现在最管用的做法：\(outcomeAdvice.zhCN)",
                zhTW: "\(verdict.rationale.zhTW) 核心原因：\(outcomeMeaning.zhTW) 現在最管用的做法：\(outcomeAdvice.zhTW)",
                en: "\(verdict.rationale.en) Core reason: \(outcomeMeaning.en) Best move now: \(outcomeAdvice.en)"
            )
        }

        let leadPrefix: LocalizedText
        switch tone {
        case .favorable:
            leadPrefix = LocalizedText(
                zhCN: "整体走势对你有利，这件事能往下推进。",
                zhTW: "整體走勢對你有利，這件事能往下推進。",
                en: "Momentum is on your side—this can move forward well."
            )
        case .conditional:
            leadPrefix = LocalizedText(
                zhCN: "事情还没定死，成败就看你接下来怎么拿捏关键一步。",
                zhTW: "事情還沒定死，成敗就看你接下來怎麼拿捏關鍵一步。",
                en: "Nothing is locked in yet—your next practical move decides how it lands."
            )
        case .cautious, .optionA, .optionB, .balancedPaths:
            leadPrefix = LocalizedText(
                zhCN: "眼下有实打实的阻力或卡点，先别硬推，把疙瘩解开更重要。",
                zhTW: "眼下有實打實的阻力或卡點，先別硬推，把疙瘩解開更重要。",
                en: "Real friction stands in the way right now—clear the knot before pushing hard."
            )
        }

        return LocalizedText(
            zhCN: "\(leadPrefix.zhCN) 结果牌落在「\(outNameCN)」：\(outcomeMeaning.zhCN) 下一步直接抓这点：\(outcomeAdvice.zhCN)",
            zhTW: "\(leadPrefix.zhTW) 結果牌落在「\(outNameTW)」：\(outcomeMeaning.zhTW) 下一步直接抓這點：\(outcomeAdvice.zhTW)",
            en: "\(leadPrefix.en) Outcome card \(outNameEN) points straight to this: \(outcomeMeaning.en) Focus on: \(outcomeAdvice.en)"
        )
    }

    private static func composePlainBreakdown(
        spread: TarotSpread,
        topic: ReadingTopic,
        pairs: [(DrawnCard, TarotCard)]
    ) -> LocalizedText {
        switch spread.id {
        case .daily, .yesNo:
            let (d, c) = pairs[0]
            let focus = c.meaning(for: d.orientation).focusText(for: topic)
            let summary = c.meaning(for: d.orientation).summary
            return LocalizedText(
                zhCN: "「\(c.name.zhCN)（\(d.orientation.localizedName.zhCN)）」点得很直接：\(summary.zhCN) 落到这件事上，\(focus.zhCN)",
                zhTW: "「\(c.name.zhTW)（\(d.orientation.localizedName.zhTW)）」點得很直接：\(summary.zhTW) 落到這件事上，\(focus.zhTW)",
                en: "\(c.name.en) (\(d.orientation.localizedName.en)) gets straight to the point: \(summary.en) In practice, \(focus.en)"
            )

        case .threeTime where pairs.count >= 3:
            let past = pairs[0], now = pairs[1], future = pairs[2]
            return LocalizedText(
                zhCN: "1. 起因（\(past.1.name.zhCN)·\(past.0.orientation.localizedName.zhCN)）：\(past.1.meaning(for: past.0.orientation).focusText(for: topic).zhCN)\n2. 眼下关键（\(now.1.name.zhCN)·\(now.0.orientation.localizedName.zhCN)）：\(now.1.meaning(for: now.0.orientation).focusText(for: topic).zhCN)\n3. 最终结果（\(future.1.name.zhCN)·\(future.0.orientation.localizedName.zhCN)）：\(future.1.meaning(for: future.0.orientation).focusText(for: topic).zhCN)",
                zhTW: "1. 起因（\(past.1.name.zhTW)·\(past.0.orientation.localizedName.zhTW)）：\(past.1.meaning(for: past.0.orientation).focusText(for: topic).zhTW)\n2. 眼下關鍵（\(now.1.name.zhTW)·\(now.0.orientation.localizedName.zhTW)）：\(now.1.meaning(for: now.0.orientation).focusText(for: topic).zhTW)\n3. 最終結果（\(future.1.name.zhTW)·\(future.0.orientation.localizedName.zhTW)）：\(future.1.meaning(for: future.0.orientation).focusText(for: topic).zhTW)",
                en: "1. Cause (\(past.1.name.en) · \(past.0.orientation.localizedName.en)): \(past.1.meaning(for: past.0.orientation).focusText(for: topic).en)\n2. Key Now (\(now.1.name.en) · \(now.0.orientation.localizedName.en)): \(now.1.meaning(for: now.0.orientation).focusText(for: topic).en)\n3. Outcome (\(future.1.name.en) · \(future.0.orientation.localizedName.en)): \(future.1.meaning(for: future.0.orientation).focusText(for: topic).en)"
            )

        case .threeMindBodySpirit where pairs.count >= 3:
            let mind = pairs[0], body = pairs[1], spirit = pairs[2]
            return LocalizedText(
                zhCN: "1. 脑子纠结的（\(mind.1.name.zhCN)·\(mind.0.orientation.localizedName.zhCN)）：\(mind.1.meaning(for: mind.0.orientation).summary.zhCN)\n2. 现实该做的（\(body.1.name.zhCN)·\(body.0.orientation.localizedName.zhCN)）：\(body.1.meaning(for: body.0.orientation).advice.zhCN)\n3. 心里真正要的（\(spirit.1.name.zhCN)·\(spirit.0.orientation.localizedName.zhCN)）：\(spirit.1.affirmation.zhCN)",
                zhTW: "1. 腦子糾結的（\(mind.1.name.zhTW)·\(mind.0.orientation.localizedName.zhTW)）：\(mind.1.meaning(for: mind.0.orientation).summary.zhTW)\n2. 現實該做的（\(body.1.name.zhTW)·\(body.0.orientation.localizedName.zhTW)）：\(body.1.meaning(for: body.0.orientation).advice.zhTW)\n3. 心裡真正要的（\(spirit.1.name.zhTW)·\(spirit.0.orientation.localizedName.zhTW)）：\(spirit.1.affirmation.zhTW)",
                en: "1. Mental Knot (\(mind.1.name.en) · \(mind.0.orientation.localizedName.en)): \(mind.1.meaning(for: mind.0.orientation).summary.en)\n2. Real Action (\(body.1.name.en) · \(body.0.orientation.localizedName.en)): \(body.1.meaning(for: body.0.orientation).advice.en)\n3. True Desire (\(spirit.1.name.en) · \(spirit.0.orientation.localizedName.en)): \(spirit.1.affirmation.en)"
            )

        case .loveVenus where pairs.count >= 5:
            let you = pairs[0], partner = pairs[1], bond = pairs[2], block = pairs[3], future = pairs[4]
            return LocalizedText(
                zhCN: "• 你这边（\(you.1.name.zhCN)）：\(you.1.meaning(for: you.0.orientation).love.zhCN)\n• TA 心里（\(partner.1.name.zhCN)）：\(partner.1.meaning(for: partner.0.orientation).love.zhCN)\n• 当前氛围（\(bond.1.name.zhCN)）：\(bond.1.meaning(for: bond.0.orientation).summary.zhCN)\n• 核心卡点（\(block.1.name.zhCN)）：\(block.1.meaning(for: block.0.orientation).advice.zhCN)\n• 后续结果（\(future.1.name.zhCN)）：\(future.1.meaning(for: future.0.orientation).love.zhCN)",
                zhTW: "• 你這邊（\(you.1.name.zhTW)）：\(you.1.meaning(for: you.0.orientation).love.zhTW)\n• TA 心裡（\(partner.1.name.zhTW)）：\(partner.1.meaning(for: partner.0.orientation).love.zhTW)\n• 當前氛圍（\(bond.1.name.zhTW)）：\(bond.1.meaning(for: bond.0.orientation).summary.zhTW)\n• 核心卡點（\(block.1.name.zhTW)）：\(block.1.meaning(for: block.0.orientation).advice.zhTW)\n• 後續結果（\(future.1.name.zhTW)）：\(future.1.meaning(for: future.0.orientation).love.zhTW)",
                en: "• Your Side (\(you.1.name.en)): \(you.1.meaning(for: you.0.orientation).love.en)\n• Their View (\(partner.1.name.en)): \(partner.1.meaning(for: partner.0.orientation).love.en)\n• Chemistry Now (\(bond.1.name.en)): \(bond.1.meaning(for: bond.0.orientation).summary.en)\n• Main Block (\(block.1.name.en)): \(block.1.meaning(for: block.0.orientation).advice.en)\n• Outcome (\(future.1.name.en)): \(future.1.meaning(for: future.0.orientation).love.en)"
            )

        default:
            // Celtic Cross (10 cards) or fallback multi-card summary
            let core = pairs[0]
            let mid = pairs[pairs.count / 2]
            let end = pairs[pairs.count - 1]
            return LocalizedText(
                zhCN: "• 眼下处境（\(core.1.name.zhCN)·\(core.0.orientation.localizedName.zhCN)）：\(core.1.meaning(for: core.0.orientation).focusText(for: topic).zhCN)\n• 关键转折（\(mid.1.name.zhCN)·\(mid.0.orientation.localizedName.zhCN)）：\(mid.1.meaning(for: mid.0.orientation).focusText(for: topic).zhCN)\n• 最终结局（\(end.1.name.zhCN)·\(end.0.orientation.localizedName.zhCN)）：\(end.1.meaning(for: end.0.orientation).focusText(for: topic).zhCN)",
                zhTW: "• 眼下處境（\(core.1.name.zhTW)·\(core.0.orientation.localizedName.zhTW)）：\(core.1.meaning(for: core.0.orientation).focusText(for: topic).zhTW)\n• 關鍵轉折（\(mid.1.name.zhTW)·\(mid.0.orientation.localizedName.zhTW)）：\(mid.1.meaning(for: mid.0.orientation).focusText(for: topic).zhTW)\n• 最終結局（\(end.1.name.zhTW)·\(end.0.orientation.localizedName.zhTW)）：\(end.1.meaning(for: end.0.orientation).focusText(for: topic).zhTW)",
                en: "• Right Now (\(core.1.name.en) · \(core.0.orientation.localizedName.en)): \(core.1.meaning(for: core.0.orientation).focusText(for: topic).en)\n• Turning Point (\(mid.1.name.en) · \(mid.0.orientation.localizedName.en)): \(mid.1.meaning(for: mid.0.orientation).focusText(for: topic).en)\n• Final Outcome (\(end.1.name.en) · \(end.0.orientation.localizedName.en)): \(end.1.meaning(for: end.0.orientation).focusText(for: topic).en)"
            )
        }
    }

    private static func buildTwoPathsQuestionAnswer(
        displayQuestion: LocalizedText,
        topic: ReadingTopic,
        pairs: [(DrawnCard, TarotCard)],
        slotInsights: [CardSlotPlainInsight],
        actionSteps: [LocalizedText],
        watchOut: LocalizedText,
        timingHint: LocalizedText
    ) -> QuestionReadingAnswer {
        let stance = pairs[0]
        let aProc = pairs[1]
        let aOut = pairs[2]
        let bProc = pairs[3]
        let bOut = pairs[4]

        let scoreA = (cardFavorableScore(drawn: aProc.0, card: aProc.1) + cardFavorableScore(drawn: aOut.0, card: aOut.1) * 2) / 3
        let scoreB = (cardFavorableScore(drawn: bProc.0, card: bProc.1) + cardFavorableScore(drawn: bOut.0, card: bOut.1) * 2) / 3
        let delta = scoreA - scoreB

        let tone: QuestionAnswerTone
        let badge: LocalizedText
        let heroDirect: LocalizedText
        let rec: LocalizedText

        if delta >= 5 {
            tone = .optionA
            badge = LocalizedText(
                zhCN: "优先选方案 A · 更顺、结果更好",
                zhTW: "優先選方案 A · 更順、結果更好",
                en: "Pick Option A · Better Flow & Payoff"
            )
            heroDirect = LocalizedText(
                zhCN: "牌面明确偏向「方案 A（第一条路）」。走这条路更容易打开局面：\(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).zhCN) 直接围绕方案 A 推进最划算。",
                zhTW: "牌面明確偏向「方案 A（第一條路）」。走這條路更容易打開局面：\(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).zhTW) 直接圍繞方案 A 推進最划算。",
                en: "The cards clearly favor Option A. Walking this path opens stronger momentum: \(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).en)"
            )
            rec = LocalizedText(
                zhCN: "方案 A 契合度 \(scoreA)%（高于方案 B 的 \(scoreB)%），结局落在「\(aOut.1.name.zhCN)」，阻力更小、兑现度更高。",
                zhTW: "方案 A 契合度 \(scoreA)%（高於方案 B 的 \(scoreB)%），結局落在「\(aOut.1.name.zhTW)」，阻力更小、兌現度更高。",
                en: "Option A scores \(scoreA)% (vs \(scoreB)% for Option B), landing on \(aOut.1.name.en) with smoother execution."
            )
        } else if delta <= -5 {
            tone = .optionB
            badge = LocalizedText(
                zhCN: "优先选方案 B · 后劲更稳更扎实",
                zhTW: "優先選方案 B · 後勁更穩更紮實",
                en: "Pick Option B · Steadier Payoff"
            )
            heroDirect = LocalizedText(
                zhCN: "牌面更建议选「方案 B（第二条路）」。比起急着冲第一条路，方案 B 的长远回报更稳：\(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).zhCN)",
                zhTW: "牌面更建議選「方案 B（第二條路）」。比起急著衝第一條路，方案 B 的長遠回報更穩：\(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).zhTW)",
                en: "The cards lean toward Option B. Its long-term payoff is noticeably steadier: \(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).en)"
            )
            rec = LocalizedText(
                zhCN: "方案 B 契合度 \(scoreB)%（高于方案 A 的 \(scoreA)%），结局落在「\(bOut.1.name.zhCN)」，隐患更少、后劲更足。",
                zhTW: "方案 B 契合度 \(scoreB)%（高於方案 A 的 \(scoreA)%），結局落在「\(bOut.1.name.zhTW)」，隱患更少、後勁更足。",
                en: "Option B scores \(scoreB)% (vs \(scoreA)% for Option A), landing on \(bOut.1.name.en) with fewer hidden risks."
            )
        } else {
            tone = .balancedPaths
            badge = LocalizedText(
                zhCN: "两条路都能成 · 看你要突破还是求稳",
                zhTW: "兩條路都能成 · 看你要突破還是求穩",
                en: "Both Viable · Pick Momentum vs. Stability"
            )
            heroDirect = LocalizedText(
                zhCN: "两条路成算很接近：想冲新机会、拿主动权就选方案 A；想稳妥过渡、要确定性就选方案 B，都不会选错。",
                zhTW: "兩條路成算很接近：想衝新機會、拿主動權就選方案 A；想穩妥過渡、要確定性就選方案 B，都不會選錯。",
                en: "Both options carry similar odds: pick Option A for fresh momentum, or Option B for steady certainty."
            )
            rec = LocalizedText(
                zhCN: "方案 A（\(scoreA)%）重在「\(aOut.1.uprightKeywords.zhCN.first ?? "突破")」，方案 B（\(scoreB)%）重在「\(bOut.1.uprightKeywords.zhCN.first ?? "稳健")」，按你最看重的一点拍板即可。",
                zhTW: "方案 A（\(scoreA)%）重在「\(aOut.1.uprightKeywords.zhTW.first ?? "突破")」，方案 B（\(scoreB)%）重在「\(bOut.1.uprightKeywords.zhTW.first ?? "穩健")」，按你最看重的一點拍板即可。",
                en: "Option A (\(scoreA)%) favors \(aOut.1.uprightKeywords.en.first ?? "momentum"); Option B (\(scoreB)%) favors \(bOut.1.uprightKeywords.en.first ?? "stability")."
            )
        }

        let summaryA = LocalizedText(
            zhCN: "过程（\(aProc.1.name.zhCN)·\(aProc.0.orientation.localizedName.zhCN)）：\(aProc.1.meaning(for: aProc.0.orientation).summary.zhCN) 结果（\(aOut.1.name.zhCN)·\(aOut.0.orientation.localizedName.zhCN)）：\(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).zhCN)",
            zhTW: "過程（\(aProc.1.name.zhTW)·\(aProc.0.orientation.localizedName.zhTW)）：\(aProc.1.meaning(for: aProc.0.orientation).summary.zhTW) 結果（\(aOut.1.name.zhTW)·\(aOut.0.orientation.localizedName.zhTW)）：\(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).zhTW)",
            en: "Process (\(aProc.1.name.en) · \(aProc.0.orientation.localizedName.en)): \(aProc.1.meaning(for: aProc.0.orientation).summary.en) Result (\(aOut.1.name.en) · \(aOut.0.orientation.localizedName.en)): \(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).en)"
        )

        let summaryB = LocalizedText(
            zhCN: "过程（\(bProc.1.name.zhCN)·\(bProc.0.orientation.localizedName.zhCN)）：\(bProc.1.meaning(for: bProc.0.orientation).summary.zhCN) 结果（\(bOut.1.name.zhCN)·\(bOut.0.orientation.localizedName.zhCN)）：\(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).zhCN)",
            zhTW: "過程（\(bProc.1.name.zhTW)·\(bProc.0.orientation.localizedName.zhTW)）：\(bProc.1.meaning(for: bProc.0.orientation).summary.zhTW) 結果（\(bOut.1.name.zhTW)·\(bOut.0.orientation.localizedName.zhTW)）：\(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).zhTW)",
            en: "Process (\(bProc.1.name.en) · \(bProc.0.orientation.localizedName.en)): \(bProc.1.meaning(for: bProc.0.orientation).summary.en) Result (\(bOut.1.name.en) · \(bOut.0.orientation.localizedName.en)): \(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).en)"
        )

        let comparison = TwoPathComparisonSummary(
            pathATitle: LocalizedText(zhCN: "方案 A（第一选择 / 主动推进）", zhTW: "方案 A（第一選擇 / 主動推進）", en: "Option A (First Choice / Proactive)"),
            pathAScore: scoreA,
            pathASummary: summaryA,
            pathBTitle: LocalizedText(zhCN: "方案 B（第二选择 / 稳守替代）", zhTW: "方案 B（第二選擇 / 穩守替代）", en: "Option B (Second Choice / Steady)"),
            pathBScore: scoreB,
            pathBSummary: summaryB,
            recommendation: rec
        )

        let cleanAdviceCN = stance.1.meaning(for: stance.0.orientation).advice.zhCN.trimmingCharacters(in: CharacterSet(charactersIn: "。.!！"))
        let cleanAdviceTW = stance.1.meaning(for: stance.0.orientation).advice.zhTW.trimmingCharacters(in: CharacterSet(charactersIn: "。.!！"))
        let stanceNote = LocalizedText(
            zhCN: "你的底线牌是「\(stance.1.name.zhCN)（\(stance.0.orientation.localizedName.zhCN)）」：\(stance.1.meaning(for: stance.0.orientation).summary.zhCN) 守住「\(cleanAdviceCN)」，选哪边都稳。",
            zhTW: "你的底線牌是「\(stance.1.name.zhTW)（\(stance.0.orientation.localizedName.zhTW)）」：\(stance.1.meaning(for: stance.0.orientation).summary.zhTW) 守住「\(cleanAdviceTW)」，選哪邊都穩。",
            en: "Your core-need card is \(stance.1.name.en) (\(stance.0.orientation.localizedName.en)): \(stance.1.meaning(for: stance.0.orientation).summary.en) Hold fast to: \(stance.1.meaning(for: stance.0.orientation).advice.en)"
        )

        return QuestionReadingAnswer(
            displayQuestion: displayQuestion,
            conclusionBadge: badge,
            tone: tone,
            confidencePercent: max(scoreA, scoreB),
            directAnswer: heroDirect,
            plainBreakdown: stanceNote,
            actionSteps: actionSteps,
            watchOut: watchOut,
            timingHint: timingHint,
            twoPathComparison: comparison,
            slotInsights: slotInsights
        )
    }

    private static func buildActionSteps(
        topic: ReadingTopic,
        pairs: [(DrawnCard, TarotCard)]
    ) -> [LocalizedText] {
        var steps: [LocalizedText] = []
        var seenCN: Set<String> = []

        // Prioritize core/present and outcome cards for concrete action takeaways
        let candidateIndices: [Int]
        if pairs.count <= 3 {
            candidateIndices = Array(pairs.indices)
        } else {
            candidateIndices = [0, pairs.count / 2, pairs.count - 1]
        }

        for idx in candidateIndices where pairs.indices.contains(idx) {
            let (drawn, card) = pairs[idx]
            let advice = card.meaning(for: drawn.orientation).advice
            if !seenCN.contains(advice.zhCN) {
                seenCN.insert(advice.zhCN)
                steps.append(advice)
            }
        }
        return steps
    }

    private static func buildWatchOut(
        spread: TarotSpread,
        topic: ReadingTopic,
        pairs: [(DrawnCard, TarotCard)]
    ) -> LocalizedText {
        // If there is a challenge position (e.g. loveVenus index 3, celticCross index 1) or a reversed card, surface it clearly
        if spread.id == .loveVenus, pairs.count > 3 {
            let (d, c) = pairs[3]
            return LocalizedText(
                zhCN: "最该避开的坑（\(c.name.zhCN)）：\(c.meaning(for: d.orientation).love.zhCN)",
                zhTW: "最該避開的坑（\(c.name.zhTW)）：\(c.meaning(for: d.orientation).love.zhTW)",
                en: "Key Pitfall (\(c.name.en)): \(c.meaning(for: d.orientation).love.en)"
            )
        }
        if let reversedPair = pairs.first(where: { $0.0.orientation == .reversed }) {
            let c = reversedPair.1
            return LocalizedText(
                zhCN: "最该留心的卡点（\(c.name.zhCN)·逆位）：\(c.reversedMeaning.summary.zhCN)",
                zhTW: "最該留心的卡點（\(c.name.zhTW)·逆位）：\(c.reversedMeaning.summary.zhTW)",
                en: "Blind Spot (\(c.name.en) Reversed): \(c.reversedMeaning.summary.en)"
            )
        }
        let first = pairs[0].1
        let kws = first.reversedKeywords
        return LocalizedText(
            zhCN: "别掉进「\(kws.zhCN.joined(separator: "、"))」的坑，按节奏稳步走就行。",
            zhTW: "別掉進「\(kws.zhTW.joined(separator: "、"))」的坑，按節奏穩步走就行。",
            en: "Avoid slipping into \(kws.en.joined(separator: ", "))—steady pacing wins."
        )
    }

    private static func buildTimingHint(
        dominant: TarotElement,
        reversedCount: Int,
        total: Int
    ) -> LocalizedText {
        if Double(reversedCount) / Double(max(1, total)) > 0.5 {
            return LocalizedText(
                zhCN: "节奏建议：先缓 3–7 天把信息摸清，别在情绪上头时急着定死。",
                zhTW: "節奏建議：先緩 3–7 天把資訊摸清，別在情緒上頭時急著定死。",
                en: "Timing: Pause 3–7 days to let facts settle before locking in a big call."
            )
        }
        switch dominant {
        case .fire:
            return LocalizedText(
                zhCN: "节奏建议：宜快不宜拖，1–2 周内趁热打铁迈出第一步最管用。",
                zhTW: "節奏建議：宜快不宜拖，1–2 週內趁熱打鐵邁出第一步最管用。",
                en: "Timing: Act within 1–2 weeks while momentum is hot."
            )
        case .air:
            return LocalizedText(
                zhCN: "节奏建议：本周内把话说开或把条件列清楚，事情很快就能推进。",
                zhTW: "節奏建議：本週內把話說開或把條件列清楚，事情很快就能推進。",
                en: "Timing: Clear the air or list the facts this week for quick progress."
            )
        case .water:
            return LocalizedText(
                zhCN: "节奏建议：急不得，未来 2–4 周顺着互动把信任攒够最稳。",
                zhTW: "節奏建議：急不得，未來 2–4 週順著互動把信任攢夠最穩。",
                en: "Timing: Build rapport naturally over the next 2–4 weeks."
            )
        case .earth:
            return LocalizedText(
                zhCN: "节奏建议：拼执行和耐力，踏实做 1–3 个月就能看到实打实的回报。",
                zhTW: "節奏建議：拼執行和耐力，踏實做 1–3 個月就能看到實打實的回報。",
                en: "Timing: Steady execution pays off tangibly over 1–3 months."
            )
        case .spirit:
            return LocalizedText(
                zhCN: "节奏建议：正赶上转折窗口，近期一旦出现新机会就果断接住。",
                zhTW: "節奏建議：正趕上轉折窗口，近期一旦出現新機會就果斷接住。",
                en: "Timing: Key window open—step in decisively when the next opening appears."
            )
        }
    }

    private static func buildSlotInsights(
        spread: TarotSpread,
        topic: ReadingTopic,
        pairs: [(DrawnCard, TarotCard)]
    ) -> [CardSlotPlainInsight] {
        pairs.map { drawn, card in
            let pos = spread.positions.indices.contains(drawn.positionIndex)
                ? spread.positions[drawn.positionIndex]
                : SpreadPosition(
                    index: drawn.positionIndex,
                    key: "slot_\(drawn.positionIndex)",
                    title: LocalizedText(zhCN: "核心重点", zhTW: "核心重點", en: "Key Point"),
                    description: LocalizedText(zhCN: "", zhTW: "", en: ""),
                    normalizedX: 0.5,
                    normalizedY: 0.5
                )

            let plainTitle = plainSlotRoleTitle(positionKey: pos.key, fallback: pos.title)
            let meaning = card.meaning(for: drawn.orientation)

            return CardSlotPlainInsight(
                positionIndex: drawn.positionIndex,
                plainRoleTitle: plainTitle,
                directMeaning: meaning.focusText(for: topic),
                practicalTip: meaning.advice
            )
        }
    }

    public static func plainSlotRoleTitle(positionKey: String, fallback: LocalizedText) -> LocalizedText {
        switch positionKey {
        case "daily_core":
            return LocalizedText(zhCN: "今天最该抓的重点", zhTW: "今天最該抓的重點", en: "Today's Main Focus")
        case "yes_no_verdict":
            return LocalizedText(zhCN: "这件事能不能成 · 直接结论", zhTW: "這件事能不能成 · 直接結論", en: "Direct Yes / No Verdict")
        case "past":
            return LocalizedText(zhCN: "事情为什么走到这一步", zhTW: "事情為什麼走到這一步", en: "Why Things Got Here")
        case "present":
            return LocalizedText(zhCN: "眼下最关键的一步", zhTW: "眼下最關鍵的一步", en: "Key Lever Right Now")
        case "future":
            return LocalizedText(zhCN: "接下来的最终结果", zhTW: "接下來的最終結果", en: "Where This Lands")
        case "mind":
            return LocalizedText(zhCN: "你脑子里在纠结什么", zhTW: "你腦子裡在糾結什麼", en: "What You're Overthinking")
        case "body":
            return LocalizedText(zhCN: "现实里最管用的行动", zhTW: "現實裡最管用的行動", en: "Most Effective Real Move")
        case "spirit":
            return LocalizedText(zhCN: "你心里真正想要的答案", zhTW: "你心裡真正想要的答案", en: "What You Truly Want")
        case "chooser_core":
            return LocalizedText(zhCN: "做选择最不能妥协的底线", zhTW: "做選擇最不能妥協的底線", en: "Your Core Bottom Line")
        case "path_a_process":
            return LocalizedText(zhCN: "选方案 A · 走起来顺不顺", zhTW: "選方案 A · 走起來順不順", en: "Option A · Day-to-Day")
        case "path_a_outcome":
            return LocalizedText(zhCN: "选方案 A · 最后结果如何", zhTW: "選方案 A · 最後結果如何", en: "Option A · Final Result")
        case "path_b_process":
            return LocalizedText(zhCN: "选方案 B · 走起来顺不顺", zhTW: "選方案 B · 走起來順不順", en: "Option B · Day-to-Day")
        case "path_b_outcome":
            return LocalizedText(zhCN: "选方案 B · 最后结果如何", zhTW: "選方案 B · 最後結果如何", en: "Option B · Final Result")
        case "your_heart":
            return LocalizedText(zhCN: "你在这段关系里的真实状态", zhTW: "你在這段關係裡的真實狀態", en: "Your True Stance")
        case "partner_heart":
            return LocalizedText(zhCN: "TA 心里对你的真实想法", zhTW: "TA 心裡對你的真實想法", en: "How They Truly Feel")
        case "bond_core":
            return LocalizedText(zhCN: "你们现在的默契与距离", zhTW: "你們現在的默契與距離", en: "Your Chemistry Right Now")
        case "hidden_challenge":
            return LocalizedText(zhCN: "挡在中间的核心卡点", zhTW: "擋在中間的核心卡點", en: "Main Unspoken Block")
        case "love_future":
            return LocalizedText(zhCN: "关系接下来的最终走向", zhTW: "關係接下來的最終走向", en: "Where This Bond Goes")
        default:
            return fallback
        }
    }
}

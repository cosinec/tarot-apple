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
                zhCN: "1张直觉速答 · 直接给出倾向与核心建议",
                zhTW: "1張直覺速答 · 直接給出傾向與核心建議",
                en: "1-Card Direct Verdict · Clear lean & core advice"
            )
            matchReason = hasPolarSignal
                ? LocalizedText(
                    zhCN: "识别到你想获得明确的是非/可行性结论，抽 1 张牌直击答案最清晰。",
                    zhTW: "識別到你想獲得明確的是非/可行性結論，抽 1 張牌直擊答案最清晰。",
                    en: "Detected a Yes/No question—1 focused card delivers the sharpest verdict."
                )
                : LocalizedText(
                    zhCN: "无需了解复杂牌阵，抽 1 张牌立刻获取针对当下困惑的直接答案。",
                    zhTW: "無需了解複雜牌陣，抽 1 張牌立刻獲取針對當下困惑的直接答案。",
                    en: "Zero Tarot jargon—draw 1 card for an immediate, focused answer."
                )

        case .storyThree:
            if topic == .growth {
                spread = TarotSpreadsRegistry.threeMindBodySpiritSpread
                plainModeTitle = LocalizedText(
                    zhCN: "3张内在梳理 · 想法 × 现实行动 × 内心真实答案",
                    zhTW: "3張內在梳理 · 想法 × 現實行動 × 內心真實答案",
                    en: "3-Card Inner Clarity · Thoughts × Action × True Voice"
                )
                matchReason = LocalizedText(
                    zhCN: "从「头脑纠结 → 现实行动 → 内心真正需求」三步帮你解开内耗、找到答案。",
                    zhTW: "從「頭腦糾結 → 現實行動 → 內心真正需求」三步幫你解開內耗、找到答案。",
                    en: "Untangles overthinking across your mind, practical reality, and deeper intuition."
                )
            } else {
                spread = TarotSpreadsRegistry.threeTimeSpread
                plainModeTitle = LocalizedText(
                    zhCN: "3张来龙去脉 · 起因背景 × 当下关键 × 最终走向",
                    zhTW: "3張來龍去脈 · 起因背景 × 當下關鍵 × 最終走向",
                    en: "3-Card Storyline · Root Cause × Key Lever × Outcome"
                )
                matchReason = LocalizedText(
                    zhCN: "最适合零基础提问：3 张牌依次看清「为什么会这样、现在关键在哪、最终结果如何」。",
                    zhTW: "最適合零基礎提問：3 張牌依次看清「為什麼會這樣、現在關鍵在哪、最終結果如何」。",
                    en: "Ideal for most questions—maps how things started, what matters now, and where it leads."
                )
            }

        case .deepFive:
            if topic == .love && !hasTwoChoiceSignal {
                spread = TarotSpreadsRegistry.loveVenusSpread
                plainModeTitle = LocalizedText(
                    zhCN: "5张关系透视 · 你的状态 × 对方心意 × 卡点与未来",
                    zhTW: "5張關係透視 · 你的狀態 × 對方心意 × 卡點與未來",
                    en: "5-Card Relationship Mirror · You × Them × Blocks & Future"
                )
                matchReason = LocalizedText(
                    zhCN: "专为感情问题匹配：同时照见你的状态、TA的真实想法、两人阻碍与关系走向。",
                    zhTW: "專為感情問題匹配：同時照見你的狀態、TA的真實想法、兩人阻礙與關係走向。",
                    en: "Tailored for relationships—reveals your heart, their feelings, hidden blocks, and future."
                )
            } else {
                spread = TarotSpreadsRegistry.twoPathsSpread
                plainModeTitle = LocalizedText(
                    zhCN: "5张双方案对比 · 平行推演两条路的体验与结果",
                    zhTW: "5張雙方案對比 · 平行推演兩條路的體驗與結果",
                    en: "5-Card Two-Path Comparison · Weigh Option A vs Option B"
                )
                matchReason = hasTwoChoiceSignal
                    ? LocalizedText(
                        zhCN: "识别到你在两个选择间纠结，5 张牌平行对比方案 A 与方案 B 的过程和结局。",
                        zhTW: "識別到你在兩個選擇間糾結，5 張牌平行對比方案 A 與方案 B 的過程和結局。",
                        en: "Detected two choices—contrasts the journey and outcome of Path A vs Path B side by side."
                    )
                    : LocalizedText(
                        zhCN: "深度对比「积极主动推进（方案 A）」与「稳守调整观望（方案 B）」两条路径的得失。",
                        zhTW: "深度對比「積極主動推進（方案 A）」與「穩守調整觀望（方案 B）」兩條路徑的得失。",
                        en: "Compares pushing ahead proactively (Path A) vs. consolidating and waiting (Path B)."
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
                zhCN: "关于近期整体局势：我当下最该看清的答案与方向是什么？",
                zhTW: "關於近期整體局勢：我當下最該看清的答案與方向是什麼？",
                en: "For my current path: what clear answer and direction should guide me now?"
            )
        case .love:
            return LocalizedText(
                zhCN: "关于感情关系：这段连接的真实状态与接下来最好的走向是什么？",
                zhTW: "關於感情關係：這段連接的真實狀態與接下來最好的走向是什麼？",
                en: "In love & relationships: what is the true dynamic and best path ahead?"
            )
        case .career:
            return LocalizedText(
                zhCN: "关于事业与学业：当前的破局关键与接下来的发展趋势是什么？",
                zhTW: "關於事業與學業：當前的破局關鍵與接下來的發展趨勢是什麼？",
                en: "For career & study: what is the key breakthrough and trajectory ahead?"
            )
        case .wealth:
            return LocalizedText(
                zhCN: "关于财富与机遇：近期如何把握增收机会并避开财务盲点？",
                zhTW: "關於財富與機遇：近期如何把握增收機會並避開財務盲點？",
                en: "For wealth & resources: how can I seize opportunities and avoid blind spots?"
            )
        case .decision:
            return LocalizedText(
                zhCN: "站在分岔路口：两条路径各自的得失与更契合我的选择是什么？",
                zhTW: "站在分岔路口：兩條路徑各自的得失與更契合我的選擇是什麼？",
                en: "At this crossroads: how do both options compare and which fits me better?"
            )
        case .growth:
            return LocalizedText(
                zhCN: "关于内在状态：如何解开当下的情绪卡点、找回笃定与力量？",
                zhTW: "關於內在狀態：如何解開當下的情緒卡點、找回篤定與力量？",
                en: "For inner clarity: how do I release emotional friction and restore calm strength?"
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
                        zhCN: "倾向肯定 · 顺势推进胜算高",
                        zhTW: "傾向肯定 · 順勢推進勝算高",
                        en: "Favorable · Green Light to Proceed"
                    ),
                    verdict.confidence
                )
            case .neutral:
                return (
                    .conditional,
                    LocalizedText(
                        zhCN: "事在人为 · 调整关键细节后可行",
                        zhTW: "事在人為 · 調整關鍵細節後可行",
                        en: "Conditional · Viable With Key Adjustment"
                    ),
                    verdict.confidence
                )
            case .no:
                return (
                    .cautious,
                    LocalizedText(
                        zhCN: "建议暂缓 · 先避开阻力再做决定",
                        zhTW: "建議暫緩 · 先避開阻力再做決定",
                        en: "Hold Back · Address Friction Before Committing"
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
                    zhCN: "局势向好 · 积极信号占上风",
                    zhTW: "局勢向好 · 積極信號佔上風",
                    en: "Promising Outlook · Momentum Favors You"
                ),
                blended
            )
        } else if blended >= 66 {
            return (
                .conditional,
                LocalizedText(
                    zhCN: "稳中有转机 · 把握主动权可破局",
                    zhTW: "穩中有轉機 · 把握主動權可破局",
                    en: "Turning Point · Your Next Move Tips the Scale"
                ),
                blended
            )
        } else {
            return (
                .cautious,
                LocalizedText(
                    zhCN: "宜先稳住阵脚 · 厘清卡点再发力",
                    zhTW: "宜先穩住陣腳 · 釐清卡點再發力",
                    en: "Proceed Mindfully · Clear Hidden Blocks First"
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
                zhCN: "\(verdict.rationale.zhCN) 具体到你关心的重点：\(outcomeMeaning.zhCN) 当下最关键的做法是——\(outcomeAdvice.zhCN)",
                zhTW: "\(verdict.rationale.zhTW) 具體到你關心的重點：\(outcomeMeaning.zhTW) 當下最關鍵的做法是——\(outcomeAdvice.zhTW)",
                en: "\(verdict.rationale.en) Specifically for what you asked: \(outcomeMeaning.en) Your clearest move right now: \(outcomeAdvice.en)"
            )
        }

        let leadPrefix: LocalizedText
        switch tone {
        case .favorable:
            leadPrefix = LocalizedText(
                zhCN: "直接给你定心丸：这件事整体朝着对你有利的方向演进。",
                zhTW: "直接給你定心丸：這件事整體朝著對你有利的方向演進。",
                en: "Here is the direct takeaway: the trajectory leans genuinely in your favor."
            )
        case .conditional:
            leadPrefix = LocalizedText(
                zhCN: "直接回答你的困惑：这件事并非定局，结果很大程度取决于你接下来的应对方式。",
                zhTW: "直接回答你的困惑：這件事並非定局，結果很大程度取決於你接下來的應對方式。",
                en: "Direct answer: the outcome isn't locked in—it hinges directly on how you handle the present turning point."
            )
        case .cautious, .optionA, .optionB, .balancedPaths:
            leadPrefix = LocalizedText(
                zhCN: "坦诚回应你的问题：眼下存在需要先化解的现实阻力或情绪卡点，不宜硬推。",
                zhTW: "坦誠回應你的問題：眼下存在需要先化解的現實阻力或情緒卡點，不宜硬推。",
                en: "Candid answer: real friction or unspoken blocks need attention right now before pushing hard."
            )
        }

        return LocalizedText(
            zhCN: "\(leadPrefix.zhCN) 决定最终走向的落点牌是「\(outNameCN)」，它直接提示：\(outcomeMeaning.zhCN) 只要你顺应「\(outcomeAdvice.zhCN)」，局面就能稳步打开。",
            zhTW: "\(leadPrefix.zhTW) 決定最終走向的落點牌是「\(outNameTW)」，它直接提示：\(outcomeMeaning.zhTW) 只要你順應「\(outcomeAdvice.zhTW)」，局面就能穩步打開。",
            en: "\(leadPrefix.en) Your outcome anchor card is \(outNameEN), showing: \(outcomeMeaning.en) When you act on \"\(outcomeAdvice.en)\", the path opens steadily."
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
                zhCN: "抽到的「\(c.name.zhCN)（\(d.orientation.localizedName.zhCN)）」点出了核心本质：\(summary.zhCN) 结合你的问题来看，\(focus.zhCN)",
                zhTW: "抽到的「\(c.name.zhTW)（\(d.orientation.localizedName.zhTW)）」點出了核心本質：\(summary.zhTW) 結合你的問題來看，\(focus.zhTW)",
                en: "\(c.name.en) (\(d.orientation.localizedName.en)) highlights the core truth: \(summary.en) Applied to your question, \(focus.en)"
            )

        case .threeTime where pairs.count >= 3:
            let past = pairs[0], now = pairs[1], future = pairs[2]
            return LocalizedText(
                zhCN: "1. 事情起因（\(past.1.name.zhCN)·\(past.0.orientation.localizedName.zhCN)）：\(past.1.meaning(for: past.0.orientation).focusText(for: topic).zhCN)\n2. 当下关键（\(now.1.name.zhCN)·\(now.0.orientation.localizedName.zhCN)）：\(now.1.meaning(for: now.0.orientation).focusText(for: topic).zhCN)\n3. 后续结果（\(future.1.name.zhCN)·\(future.0.orientation.localizedName.zhCN)）：\(future.1.meaning(for: future.0.orientation).focusText(for: topic).zhCN)",
                zhTW: "1. 事情起因（\(past.1.name.zhTW)·\(past.0.orientation.localizedName.zhTW)）：\(past.1.meaning(for: past.0.orientation).focusText(for: topic).zhTW)\n2. 當下關鍵（\(now.1.name.zhTW)·\(now.0.orientation.localizedName.zhTW)）：\(now.1.meaning(for: now.0.orientation).focusText(for: topic).zhTW)\n3. 後續結果（\(future.1.name.zhTW)·\(future.0.orientation.localizedName.zhTW)）：\(future.1.meaning(for: future.0.orientation).focusText(for: topic).zhTW)",
                en: "1. How It Started (\(past.1.name.en) · \(past.0.orientation.localizedName.en)): \(past.1.meaning(for: past.0.orientation).focusText(for: topic).en)\n2. What Matters Now (\(now.1.name.en) · \(now.0.orientation.localizedName.en)): \(now.1.meaning(for: now.0.orientation).focusText(for: topic).en)\n3. Where It Leads (\(future.1.name.en) · \(future.0.orientation.localizedName.en)): \(future.1.meaning(for: future.0.orientation).focusText(for: topic).en)"
            )

        case .threeMindBodySpirit where pairs.count >= 3:
            let mind = pairs[0], body = pairs[1], spirit = pairs[2]
            return LocalizedText(
                zhCN: "1. 头脑里的纠结（\(mind.1.name.zhCN)·\(mind.0.orientation.localizedName.zhCN)）：\(mind.1.meaning(for: mind.0.orientation).summary.zhCN)\n2. 现实中的行动支点（\(body.1.name.zhCN)·\(body.0.orientation.localizedName.zhCN)）：\(body.1.meaning(for: body.0.orientation).advice.zhCN)\n3. 内心真正的答案（\(spirit.1.name.zhCN)·\(spirit.0.orientation.localizedName.zhCN)）：\(spirit.1.affirmation.zhCN)",
                zhTW: "1. 頭腦裡的糾結（\(mind.1.name.zhTW)·\(mind.0.orientation.localizedName.zhTW)）：\(mind.1.meaning(for: mind.0.orientation).summary.zhTW)\n2. 現實中的行動支點（\(body.1.name.zhTW)·\(body.0.orientation.localizedName.zhTW)）：\(body.1.meaning(for: body.0.orientation).advice.zhTW)\n3. 內心真正的答案（\(spirit.1.name.zhTW)·\(spirit.0.orientation.localizedName.zhTW)）：\(spirit.1.affirmation.zhTW)",
                en: "1. What Your Mind Is Weighing (\(mind.1.name.en) · \(mind.0.orientation.localizedName.en)): \(mind.1.meaning(for: mind.0.orientation).summary.en)\n2. Practical Grounding (\(body.1.name.en) · \(body.0.orientation.localizedName.en)): \(body.1.meaning(for: body.0.orientation).advice.en)\n3. Your Inner Truth (\(spirit.1.name.en) · \(spirit.0.orientation.localizedName.en)): \(spirit.1.affirmation.en)"
            )

        case .loveVenus where pairs.count >= 5:
            let you = pairs[0], partner = pairs[1], bond = pairs[2], block = pairs[3], future = pairs[4]
            return LocalizedText(
                zhCN: "• 你的状态（\(you.1.name.zhCN)）：\(you.1.meaning(for: you.0.orientation).love.zhCN)\n• 对方的真实心意（\(partner.1.name.zhCN)）：\(partner.1.meaning(for: partner.0.orientation).love.zhCN)\n• 两人当前连接（\(bond.1.name.zhCN)）：\(bond.1.meaning(for: bond.0.orientation).summary.zhCN)\n• 需要化解的卡点（\(block.1.name.zhCN)）：\(block.1.meaning(for: block.0.orientation).advice.zhCN)\n• 关系接下来走向（\(future.1.name.zhCN)）：\(future.1.meaning(for: future.0.orientation).love.zhCN)",
                zhTW: "• 你的狀態（\(you.1.name.zhTW)）：\(you.1.meaning(for: you.0.orientation).love.zhTW)\n• 對方的真實心意（\(partner.1.name.zhTW)）：\(partner.1.meaning(for: partner.0.orientation).love.zhTW)\n• 兩人當前連接（\(bond.1.name.zhTW)）：\(bond.1.meaning(for: bond.0.orientation).summary.zhTW)\n• 需要化解的卡點（\(block.1.name.zhTW)）：\(block.1.meaning(for: block.0.orientation).advice.zhTW)\n• 關係接下來走向（\(future.1.name.zhTW)）：\(future.1.meaning(for: future.0.orientation).love.zhTW)",
                en: "• Your Heart (\(you.1.name.en)): \(you.1.meaning(for: you.0.orientation).love.en)\n• Their True Feelings (\(partner.1.name.en)): \(partner.1.meaning(for: partner.0.orientation).love.en)\n• Present Dynamic (\(bond.1.name.en)): \(bond.1.meaning(for: bond.0.orientation).summary.en)\n• Key Friction to Ease (\(block.1.name.en)): \(block.1.meaning(for: block.0.orientation).advice.en)\n• Relationship Trajectory (\(future.1.name.en)): \(future.1.meaning(for: future.0.orientation).love.en)"
            )

        default:
            // Celtic Cross (10 cards) or fallback multi-card summary
            let core = pairs[0]
            let mid = pairs[pairs.count / 2]
            let end = pairs[pairs.count - 1]
            return LocalizedText(
                zhCN: "• 核心处境（\(core.1.name.zhCN)·\(core.0.orientation.localizedName.zhCN)）：\(core.1.meaning(for: core.0.orientation).focusText(for: topic).zhCN)\n• 关键转折力量（\(mid.1.name.zhCN)·\(mid.0.orientation.localizedName.zhCN)）：\(mid.1.meaning(for: mid.0.orientation).focusText(for: topic).zhCN)\n• 远期最终落点（\(end.1.name.zhCN)·\(end.0.orientation.localizedName.zhCN)）：\(end.1.meaning(for: end.0.orientation).focusText(for: topic).zhCN)",
                zhTW: "• 核心處境（\(core.1.name.zhTW)·\(core.0.orientation.localizedName.zhTW)）：\(core.1.meaning(for: core.0.orientation).focusText(for: topic).zhTW)\n• 關鍵轉折力量（\(mid.1.name.zhTW)·\(mid.0.orientation.localizedName.zhTW)）：\(mid.1.meaning(for: mid.0.orientation).focusText(for: topic).zhTW)\n• 遠期最終落點（\(end.1.name.zhTW)·\(end.0.orientation.localizedName.zhTW)）：\(end.1.meaning(for: end.0.orientation).focusText(for: topic).zhTW)",
                en: "• Core Reality (\(core.1.name.en) · \(core.0.orientation.localizedName.en)): \(core.1.meaning(for: core.0.orientation).focusText(for: topic).en)\n• Turning Force (\(mid.1.name.en) · \(mid.0.orientation.localizedName.en)): \(mid.1.meaning(for: mid.0.orientation).focusText(for: topic).en)\n• Final Destination (\(end.1.name.en) · \(end.0.orientation.localizedName.en)): \(end.1.meaning(for: end.0.orientation).focusText(for: topic).en)"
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
                zhCN: "更推荐方案 A · 顺畅度与结果更优",
                zhTW: "更推薦方案 A · 順暢度與結果更優",
                en: "Path A Favored · Stronger Flow & Outcome"
            )
            heroDirect = LocalizedText(
                zhCN: "针对你的抉择，牌面明确偏向「方案 A（第一条路）」。选择这条路更能顺势打开局面：\(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).zhCN) 建议优先围绕方案 A 推进落地。",
                zhTW: "針對你的抉擇，牌面明確偏向「方案 A（第一條路）」。選擇這條路更能順勢打開局面：\(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).zhTW) 建議優先圍繞方案 A 推進落地。",
                en: "For your choice, the cards clearly favor Option A (first path). Moving down this path opens stronger momentum: \(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).en)"
            )
            rec = LocalizedText(
                zhCN: "双路径对比结论：方案 A 综合契合度 \(scoreA)%（高于方案 B 的 \(scoreB)%），最终落点在「\(aOut.1.name.zhCN)」，推进阻力更小、兑现度更高。",
                zhTW: "雙路徑對比結論：方案 A 綜合契合度 \(scoreA)%（高於方案 B 的 \(scoreB)%），最終落點在「\(aOut.1.name.zhTW)」，推進阻力更小、兌現度更高。",
                en: "Side-by-side verdict: Path A aligns at \(scoreA)% (vs \(scoreB)% for Path B), landing on \(aOut.1.name.en) with smoother execution."
            )
        } else if delta <= -5 {
            tone = .optionB
            badge = LocalizedText(
                zhCN: "更推荐方案 B · 长远回报更稳妥",
                zhTW: "更推薦方案 B · 長遠回報更穩妥",
                en: "Path B Favored · Steadier Long-Term Payoff"
            )
            heroDirect = LocalizedText(
                zhCN: "针对你的抉择，牌面更建议选择「方案 B（第二条路）」。相比急于走第一条路，方案 B 的远期回馈更扎实：\(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).zhCN)",
                zhTW: "針對你的抉擇，牌面更建議選擇「方案 B（第二條路）」。相比急於走第一條路，方案 B 的遠期回饋更紮實：\(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).zhTW)",
                en: "For your choice, the cards lean toward Option B (second path). Its long-term payoff is noticeably steadier: \(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).en)"
            )
            rec = LocalizedText(
                zhCN: "双路径对比结论：方案 B 综合契合度 \(scoreB)%（高于方案 A 的 \(scoreA)%），最终落点在「\(bOut.1.name.zhCN)」，走起来隐患更少、后劲更足。",
                zhTW: "雙路徑對比結論：方案 B 綜合契合度 \(scoreB)%（高於方案 A 的 \(scoreA)%），最終落點在「\(bOut.1.name.zhTW)」，走起來隱患更少、後勁更足。",
                en: "Side-by-side verdict: Path B aligns at \(scoreB)% (vs \(scoreA)% for Path B), culminating in \(bOut.1.name.en) with fewer hidden risks."
            )
        } else {
            tone = .balancedPaths
            badge = LocalizedText(
                zhCN: "两条路势均力敌 · 按你最看重的诉求拍板",
                zhTW: "兩條路勢均力敵 · 按你最看重的訴求拍板",
                en: "Closely Matched · Choose by Your Top Priority"
            )
            heroDirect = LocalizedText(
                zhCN: "两条路径并非对错之分，整体成算十分接近：如果你想追求新突破与主动权，选方案 A；如果你更看重稳妥过渡与确定性，选方案 B 同样能走通。",
                zhTW: "兩條路徑並非對錯之分，整體成算十分接近：如果你想追求新突破與主動權，選方案 A；如果你更看重穩妥過渡與確定性，選方案 B 同樣能走通。",
                en: "Neither path is a mistake—both carry comparable promise. Choose Option A if you prize fresh momentum and initiative, or Option B if you value steady certainty."
            )
            rec = LocalizedText(
                zhCN: "双路径对比结论：方案 A（\(scoreA)%）主打「\(aOut.1.uprightKeywords.zhCN.first ?? "突破")」，方案 B（\(scoreB)%）主打「\(bOut.1.uprightKeywords.zhCN.first ?? "稳健")」，按当下最核心诉求定夺即可。",
                zhTW: "雙路徑對比結論：方案 A（\(scoreA)%）主打「\(aOut.1.uprightKeywords.zhTW.first ?? "突破")」，方案 B（\(scoreB)%）主打「\(bOut.1.uprightKeywords.zhTW.first ?? "穩健")」，按當下最核心訴求定奪即可。",
                en: "Side-by-side verdict: Path A (\(scoreA)%) emphasizes \(aOut.1.uprightKeywords.en.first ?? "momentum"), while Path B (\(scoreB)%) emphasizes \(bOut.1.uprightKeywords.en.first ?? "stability")."
            )
        }

        let summaryA = LocalizedText(
            zhCN: "过程（\(aProc.1.name.zhCN)·\(aProc.0.orientation.localizedName.zhCN)）：\(aProc.1.meaning(for: aProc.0.orientation).summary.zhCN) 远期结果（\(aOut.1.name.zhCN)·\(aOut.0.orientation.localizedName.zhCN)）：\(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).zhCN)",
            zhTW: "過程（\(aProc.1.name.zhTW)·\(aProc.0.orientation.localizedName.zhTW)）：\(aProc.1.meaning(for: aProc.0.orientation).summary.zhTW) 遠期結果（\(aOut.1.name.zhTW)·\(aOut.0.orientation.localizedName.zhTW)）：\(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).zhTW)",
            en: "Process (\(aProc.1.name.en) · \(aProc.0.orientation.localizedName.en)): \(aProc.1.meaning(for: aProc.0.orientation).summary.en) Outcome (\(aOut.1.name.en) · \(aOut.0.orientation.localizedName.en)): \(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).en)"
        )

        let summaryB = LocalizedText(
            zhCN: "过程（\(bProc.1.name.zhCN)·\(bProc.0.orientation.localizedName.zhCN)）：\(bProc.1.meaning(for: bProc.0.orientation).summary.zhCN) 远期结果（\(bOut.1.name.zhCN)·\(bOut.0.orientation.localizedName.zhCN)）：\(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).zhCN)",
            zhTW: "過程（\(bProc.1.name.zhTW)·\(bProc.0.orientation.localizedName.zhTW)）：\(bProc.1.meaning(for: bProc.0.orientation).summary.zhTW) 遠期結果（\(bOut.1.name.zhTW)·\(bOut.0.orientation.localizedName.zhTW)）：\(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).zhTW)",
            en: "Process (\(bProc.1.name.en) · \(bProc.0.orientation.localizedName.en)): \(bProc.1.meaning(for: bProc.0.orientation).summary.en) Outcome (\(bOut.1.name.en) · \(bOut.0.orientation.localizedName.en)): \(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).en)"
        )

        let comparison = TwoPathComparisonSummary(
            pathATitle: LocalizedText(zhCN: "方案 A（第一选择 / 积极推进）", zhTW: "方案 A（第一選擇 / 積極推進）", en: "Option A (First Choice / Proactive)"),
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
            zhCN: "你站在岔路口的真实状态由「\(stance.1.name.zhCN)（\(stance.0.orientation.localizedName.zhCN)）」映照：\(stance.1.meaning(for: stance.0.orientation).summary.zhCN) 只要守住「\(cleanAdviceCN)」这条原则，你就不会选错。",
            zhTW: "你站在岔路口的真實狀態由「\(stance.1.name.zhTW)（\(stance.0.orientation.localizedName.zhTW)）」映照：\(stance.1.meaning(for: stance.0.orientation).summary.zhTW) 只要守住「\(cleanAdviceTW)」這條原則，你就不會選錯。",
            en: "Your present footing at this crossroads is mirrored by \(stance.1.name.en) (\(stance.0.orientation.localizedName.en)): \(stance.1.meaning(for: stance.0.orientation).summary.en) Anchor yourself in: \(stance.1.meaning(for: stance.0.orientation).advice.en)"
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
                zhCN: "感情避坑提醒（\(c.name.zhCN)）：\(c.meaning(for: d.orientation).love.zhCN)",
                zhTW: "感情避坑提醒（\(c.name.zhTW)）：\(c.meaning(for: d.orientation).love.zhTW)",
                en: "Relationship Watch-Out (\(c.name.en)): \(c.meaning(for: d.orientation).love.en)"
            )
        }
        if let reversedPair = pairs.first(where: { $0.0.orientation == .reversed }) {
            let c = reversedPair.1
            return LocalizedText(
                zhCN: "需要留意的盲区（\(c.name.zhCN)·逆位）：\(c.reversedMeaning.summary.zhCN)",
                zhTW: "需要留意的盲區（\(c.name.zhTW)·逆位）：\(c.reversedMeaning.summary.zhTW)",
                en: "Blind Spot to Avoid (\(c.name.en) Reversed): \(c.reversedMeaning.summary.en)"
            )
        }
        let first = pairs[0].1
        let kws = first.reversedKeywords
        return LocalizedText(
            zhCN: "推进过程中请避免滑向「\(kws.zhCN.joined(separator: "、"))」，保持节奏稳健即可。",
            zhTW: "推進過程中請避免滑向「\(kws.zhTW.joined(separator: "、"))」，保持節奏穩健即可。",
            en: "As you move forward, avoid slipping into \(kws.en.joined(separator: ", "))—steady pacing wins."
        )
    }

    private static func buildTimingHint(
        dominant: TarotElement,
        reversedCount: Int,
        total: Int
    ) -> LocalizedText {
        if Double(reversedCount) / Double(max(1, total)) > 0.5 {
            return LocalizedText(
                zhCN: "行动时机：先给自己 3–7 天沉淀信息、厘清思绪，不必在情绪上头时仓促拍板。",
                zhTW: "行動時機：先給自己 3–7 天沉澱資訊、釐清思緒，不必在情緒上頭時倉促拍板。",
                en: "Timing Signal: Give yourself 3–7 days to let facts settle before making a permanent call."
            )
        }
        switch dominant {
        case .fire:
            return LocalizedText(
                zhCN: "行动时机：节奏偏快，未来 1–2 周内趁热打铁主动迈出第一步效果最佳。",
                zhTW: "行動時機：節奏偏快，未來 1–2 週內趁熱打鐵主動邁出第一步效果最佳。",
                en: "Timing Signal: Fast momentum—taking your first concrete step within 1–2 weeks works best."
            )
        case .air:
            return LocalizedText(
                zhCN: "行动时机：关键在沟通与信息确认，本周内把话说开或把方案列清就能迅速推进。",
                zhTW: "行動時機：關鍵在溝通與資訊確認，本週內把話說開或把方案列清就能迅速推進。",
                en: "Timing Signal: Clarity unlocks speed—have the candid conversation or map the facts this week."
            )
        case .water:
            return LocalizedText(
                zhCN: "行动时机：重在循序升温与建立信任，顺着互动默契在未来 2–4 周自然推进最稳。",
                zhTW: "行動時機：重在循序升溫與建立信任，順著互動默契在未來 2–4 週自然推進最穩。",
                en: "Timing Signal: Gentle pacing—let trust and emotional rapport build naturally over 2–4 weeks."
            )
        case .earth:
            return LocalizedText(
                zhCN: "行动时机：属于长期主义见效期，按部就班落地执行，1–3 个月内会看到扎实回报。",
                zhTW: "行動時機：屬於長期主義見效期，按部就班落地執行，1–3 個月內會看到紮實回報。",
                en: "Timing Signal: Steady compounding—consistent execution brings tangible results over 1–3 months."
            )
        case .spirit:
            return LocalizedText(
                zhCN: "行动时机：正处在关键转折窗口，留意近期出现的契机信号，顺势而为事半功倍。",
                zhTW: "行動時機：正處在關鍵轉折窗口，留意近期出現的契機信號，順勢而為事半功倍。",
                en: "Timing Signal: Pivotal window—watch for upcoming synchronicities and align decisively."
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
                    title: LocalizedText(zhCN: "核心指引", zhTW: "核心指引", en: "Core Insight"),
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
            return LocalizedText(zhCN: "今日核心提示", zhTW: "今日核心提示", en: "Today's Core Message")
        case "yes_no_verdict":
            return LocalizedText(zhCN: "针对你问题的直接结论", zhTW: "針對你問題的直接結論", en: "Direct Verdict for Your Question")
        case "past":
            return LocalizedText(zhCN: "第1步 · 事情为什么会走到这一步", zhTW: "第1步 · 事情為什麼會走到這一步", en: "Step 1 · How Things Got Here")
        case "present":
            return LocalizedText(zhCN: "第2步 · 眼下最关键的核心焦点", zhTW: "第2步 · 眼下最關鍵的核心焦點", en: "Step 2 · What Matters Most Right Now")
        case "future":
            return LocalizedText(zhCN: "第3步 · 事情接下来的发展与结果", zhTW: "第3步 · 事情接下來的發展與結果", en: "Step 3 · Where This Naturally Leads")
        case "mind":
            return LocalizedText(zhCN: "第1面 · 你头脑里正在纠结的事", zhTW: "第1面 · 你頭腦裡正在糾結的事", en: "Lens 1 · What Your Mind Is Overthinking")
        case "body":
            return LocalizedText(zhCN: "第2面 · 现实生活中最该做的行动", zhTW: "第2面 · 現實生活中最該做的行動", en: "Lens 2 · Concrete Action in Real Life")
        case "spirit":
            return LocalizedText(zhCN: "第3面 · 你内心深处真正想要的答案", zhTW: "第3面 · 你內心深處真正想要的答案", en: "Lens 3 · What Your Heart Truly Wants")
        case "chooser_core":
            return LocalizedText(zhCN: "立足点 · 你做选择时最该看清的本心", zhTW: "立足點 · 你做選擇時最該看清的本心", en: "Your Stance · What You Truly Need")
        case "path_a_process":
            return LocalizedText(zhCN: "方案 A · 选这条路的过程体验", zhTW: "方案 A · 選這條路的過程體驗", en: "Option A · What the Journey Feels Like")
        case "path_a_outcome":
            return LocalizedText(zhCN: "方案 A · 选这条路的最终结果", zhTW: "方案 A · 選這條路的最終結果", en: "Option A · Where It Ultimately Leads")
        case "path_b_process":
            return LocalizedText(zhCN: "方案 B · 选这条路的过程体验", zhTW: "方案 B · 選這條路的過程體驗", en: "Option B · What the Journey Feels Like")
        case "path_b_outcome":
            return LocalizedText(zhCN: "方案 B · 选这条路的最终结果", zhTW: "方案 B · 選這條路的最終結果", en: "Option B · Where It Ultimately Leads")
        case "your_heart":
            return LocalizedText(zhCN: "你的状态 · 你在这段关系里的真实投入", zhTW: "你的狀態 · 你在這段關係裡的真實投入", en: "Your Side · Your True Emotional Stance")
        case "partner_heart":
            return LocalizedText(zhCN: "对方心意 · TA内心对你的真实想法", zhTW: "對方心意 · TA內心對你的真實想法", en: "Their Side · How They Truly Feel")
        case "bond_core":
            return LocalizedText(zhCN: "关系现状 · 你们之间真实的连接默契", zhTW: "關係現狀 · 你們之間真實的連接默契", en: "Current Bond · Shared Chemistry Now")
        case "hidden_challenge":
            return LocalizedText(zhCN: "核心卡点 · 阻碍关系升温的隐患", zhTW: "核心卡點 · 阻礙關係升溫的隱患", en: "Hidden Block · What Needs Gentle Care")
        case "love_future":
            return LocalizedText(zhCN: "关系走向 · 接下来最可能的发展结果", zhTW: "關係走向 · 接下來最可能的發展結果", en: "Future Trend · Where This Bond Leads")
        default:
            return fallback
        }
    }
}

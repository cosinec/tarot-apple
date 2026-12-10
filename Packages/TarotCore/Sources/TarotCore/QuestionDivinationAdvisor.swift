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

    /// Concise, natural single-line inspiration chip label for the Sanctuary altar (avoids repeating 25-character paragraphs below the input box).
    public var sanctuaryChipLabel: LocalizedText {
        switch id {
        case "general_0":
            return LocalizedText(zhCN: "心里的事能成吗", zhTW: "心裡的事能成嗎", en: "Will it work out?")
        case "general_1":
            return LocalizedText(zhCN: "近期转机与盲点", zhTW: "近期轉機與盲點", en: "Turns & blind spots")
        case "general_2":
            return LocalizedText(zhCN: "下个月重点抓哪", zhTW: "下個月重點抓哪", en: "Next month's focus")
        case "general_3":
            return LocalizedText(zhCN: "当下最重要提醒", zhTW: "當下最重要提醒", en: "One key reminder")
        case "love_0":
            return LocalizedText(zhCN: "TA心里怎么看我", zhTW: "TA心裡怎麼看我", en: "How they see me")
        case "love_1":
            return LocalizedText(zhCN: "这段关系怎么走", zhTW: "這段關係怎麼走", en: "Where we're going")
        case "love_2":
            return LocalizedText(zhCN: "该主动还是观望", zhTW: "該主動還是觀望", en: "Reach out or wait")
        case "love_3":
            return LocalizedText(zhCN: "近期有好桃花吗", zhTW: "近期有好桃花嗎", en: "New romance soon?")
        case "career_0":
            return LocalizedText(zhCN: "面试项目能成吗", zhTW: "面試項目能成嗎", en: "Will I succeed?")
        case "career_1":
            return LocalizedText(zhCN: "当前瓶颈怎么破", zhTW: "當前瓶頸怎麼破", en: "Break this plateau")
        case "career_2":
            return LocalizedText(zhCN: "跳槽还是留原岗", zhTW: "跳槽還是留原崗", en: "Switch or stay?")
        case "career_3":
            return LocalizedText(zhCN: "近期职场抓什么", zhTW: "近期職場抓什麼", en: "Top career focus")
        case "wealth_0":
            return LocalizedText(zhCN: "这笔钱值得投吗", zhTW: "這筆錢值得投嗎", en: "Worth investing?")
        case "wealth_1":
            return LocalizedText(zhCN: "近期财运与隐患", zhTW: "近期財運與隱患", en: "Money flow & risk")
        case "wealth_2":
            return LocalizedText(zhCN: "守成还是拓副业", zhTW: "守成還是拓副業", en: "Save or expand?")
        case "wealth_3":
            return LocalizedText(zhCN: "财务压力怎么解", zhTW: "財務壓力怎麼解", en: "Ease money stress")
        case "decision_0":
            return LocalizedText(zhCN: "方案A还是方案B", zhTW: "方案A還是方案B", en: "Option A or B?")
        case "decision_1":
            return LocalizedText(zhCN: "果断出手或暂缓", zhTW: "果斷出手或暫緩", en: "Act now or wait?")
        case "decision_2":
            return LocalizedText(zhCN: "继续坚持或放手", zhTW: "繼續堅持或放手", en: "Hold on or let go")
        case "decision_3":
            return LocalizedText(zhCN: "现在改变更好吗", zhTW: "現在改變更好嗎", en: "Better to change?")
        case "growth_0":
            return LocalizedText(zhCN: "焦虑内耗怎么破", zhTW: "焦慮內耗怎麼破", en: "Ease my anxiety")
        case "growth_1":
            return LocalizedText(zhCN: "当下卡住的课题", zhTW: "當下卡住的課題", en: "Key inner lesson")
        case "growth_2":
            return LocalizedText(zhCN: "我潜在优势在哪", zhTW: "我潛在優勢在哪", en: "Hidden strengths")
        case "growth_3":
            return LocalizedText(zhCN: "内心与行动对齐", zhTW: "內心與行動對齊", en: "Align heart & act")
        default:
            return tag
        }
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
            spread = trimmed.isEmpty && topic == .general && !hasPolarSignal && preferredDepth == nil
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
                let resolvedPair = resolveTwoChoiceOptions(question: trimmed, topic: topic)
                let isGenericAB = isLiteralOptionABPair(resolvedPair.choiceA, resolvedPair.choiceB)
                if isGenericAB {
                    plainModeTitle = LocalizedText(
                        zhCN: "5张二选一 · 方案 A 和方案 B 直接比得失",
                        zhTW: "5張二選一 · 方案 A 和方案 B 直接比得失",
                        en: "5-Card A vs. B · Side-by-Side Comparison"
                    )
                    matchReason = LocalizedText(
                        zhCN: "你在两条路之间纠结，5 张牌直接对比选 A 和选 B 的过程体验与最终结果。",
                        zhTW: "你在兩條路之間糾結，5 張牌直接對比選 A 和選 B 的過程體驗與最終結果。",
                        en: "Compares walking Option A vs. Option B side by side—process and final result."
                    )
                } else {
                    let shortA = compactChoiceBadge(resolvedPair.choiceA)
                    let shortB = compactChoiceBadge(resolvedPair.choiceB)
                    plainModeTitle = LocalizedText(
                        zhCN: "5张二选一 ·「\(shortA.zhCN)」对比「\(shortB.zhCN)」",
                        zhTW: "5張二選一 ·「\(shortA.zhTW)」對比「\(shortB.zhTW)」",
                        en: "5-Card Choice · \(shortA.en) vs. \(shortB.en)"
                    )
                    matchReason = LocalizedText(
                        zhCN: "拆成 5 道专属问题：先定底线，再逐一对比「\(resolvedPair.choiceA.zhCN)」与「\(resolvedPair.choiceB.zhCN)」的过程和结局。",
                        zhTW: "拆成 5 道專屬問題：先定底線，再逐一對比「\(resolvedPair.choiceA.zhTW)」與「\(resolvedPair.choiceB.zhTW)」的過程和結局。",
                        en: "5 tailored prompts compare \(resolvedPair.choiceA.en) vs. \(resolvedPair.choiceB.en)—process and final outcome."
                    )
                }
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

        let promptPlan = buildQuestionPromptPlan(
            question: trimmed,
            topic: topic,
            spread: spread
        )
        let slotInsights = buildSlotInsights(
            spread: spread,
            topic: topic,
            pairs: pairs,
            promptPlan: promptPlan
        )
        let timingHint = buildTimingHint(
            dominant: dominantElement,
            reversedCount: pairs.filter { $0.0.orientation == .reversed }.count,
            total: pairs.count
        )
        let watchOut = buildWatchOut(spread: spread, topic: topic, pairs: pairs)
        let actionSteps = buildActionSteps(topic: topic, pairs: pairs)

        // Specialized Two-Path decision synthesis anchored to the user's real options
        if spread.id == .twoPaths && pairs.count >= 5 {
            return buildTwoPathsQuestionAnswer(
                displayQuestion: displayQuestion,
                topic: topic,
                promptPlan: promptPlan,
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
        promptPlan: QuestionPromptPlan,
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

        let optA = promptPlan.choiceALabel ?? LocalizedText(zhCN: "方案 A", zhTW: "方案 A", en: "Option A")
        let optB = promptPlan.choiceBLabel ?? LocalizedText(zhCN: "方案 B", zhTW: "方案 B", en: "Option B")
        let isGenericAB = isLiteralOptionABPair(optA, optB)
        let shortA = compactChoiceBadge(optA)
        let shortB = compactChoiceBadge(optB)

        let scoreA = (cardFavorableScore(drawn: aProc.0, card: aProc.1) + cardFavorableScore(drawn: aOut.0, card: aOut.1) * 2) / 3
        let scoreB = (cardFavorableScore(drawn: bProc.0, card: bProc.1) + cardFavorableScore(drawn: bOut.0, card: bOut.1) * 2) / 3
        let delta = scoreA - scoreB

        let tone: QuestionAnswerTone
        let badge: LocalizedText
        let heroDirect: LocalizedText
        let rec: LocalizedText

        if delta >= 5 {
            tone = .optionA
            badge = isGenericAB
                ? LocalizedText(
                    zhCN: "优先选方案 A · 更顺、结果更好",
                    zhTW: "優先選方案 A · 更順、結果更好",
                    en: "Pick Option A · Better Flow & Payoff"
                )
                : LocalizedText(
                    zhCN: "优先选「\(shortA.zhCN)」· 更顺、结果更好",
                    zhTW: "優先選「\(shortA.zhTW)」· 更順、結果更好",
                    en: "Lean Toward \(shortA.en) · Better Flow & Payoff"
                )
            heroDirect = LocalizedText(
                zhCN: "牌面明确偏向「\(optA.zhCN)」。走这条路更容易打开局面：\(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).zhCN) 直接围绕「\(optA.zhCN)」推进最划算。",
                zhTW: "牌面明確偏向「\(optA.zhTW)」。走這條路更容易打開局面：\(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).zhTW) 直接圍繞「\(optA.zhTW)」推進最划算。",
                en: "The cards clearly favor \(optA.en). Walking this path opens stronger momentum: \(aOut.1.meaning(for: aOut.0.orientation).focusText(for: topic).en)"
            )
            rec = LocalizedText(
                zhCN: "「\(optA.zhCN)」契合度 \(scoreA)%（高于「\(optB.zhCN)」的 \(scoreB)%），结局落在「\(aOut.1.name.zhCN)」，阻力更小、兑现度更高。",
                zhTW: "「\(optA.zhTW)」契合度 \(scoreA)%（高於「\(optB.zhTW)」的 \(scoreB)%），結局落在「\(aOut.1.name.zhTW)」，阻力更小、兌現度更高。",
                en: "\(optA.en) scores \(scoreA)% (vs \(scoreB)% for \(optB.en)), landing on \(aOut.1.name.en) with smoother execution."
            )
        } else if delta <= -5 {
            tone = .optionB
            badge = isGenericAB
                ? LocalizedText(
                    zhCN: "优先选方案 B · 后劲更稳更扎实",
                    zhTW: "優先選方案 B · 後勁更穩更紮實",
                    en: "Pick Option B · Steadier Payoff"
                )
                : LocalizedText(
                    zhCN: "优先选「\(shortB.zhCN)」· 后劲更稳更扎实",
                    zhTW: "優先選「\(shortB.zhTW)」· 後勁更穩更紮實",
                    en: "Lean Toward \(shortB.en) · Steadier Payoff"
                )
            heroDirect = LocalizedText(
                zhCN: "牌面更建议选择「\(optB.zhCN)」。比起急着选「\(optA.zhCN)」，走「\(optB.zhCN)」的长远回报更稳：\(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).zhCN)",
                zhTW: "牌面更建議選擇「\(optB.zhTW)」。比起急著選「\(optA.zhTW)」，走「\(optB.zhTW)」的長遠回報更穩：\(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).zhTW)",
                en: "The cards lean toward \(optB.en). Compared with \(optA.en), its long-term payoff is noticeably steadier: \(bOut.1.meaning(for: bOut.0.orientation).focusText(for: topic).en)"
            )
            rec = LocalizedText(
                zhCN: "「\(optB.zhCN)」契合度 \(scoreB)%（高于「\(optA.zhCN)」的 \(scoreA)%），结局落在「\(bOut.1.name.zhCN)」，隐患更少、后劲更足。",
                zhTW: "「\(optB.zhTW)」契合度 \(scoreB)%（高於「\(optA.zhTW)」的 \(scoreA)%），結局落在「\(bOut.1.name.zhTW)」，隱患更少、後勁更足。",
                en: "\(optB.en) scores \(scoreB)% (vs \(scoreA)% for \(optA.en)), landing on \(bOut.1.name.en) with fewer hidden risks."
            )
        } else {
            tone = .balancedPaths
            badge = LocalizedText(
                zhCN: "两条路都能成 · 看你眼下更看重什么",
                zhTW: "兩條路都能成 · 看你眼下更看重什麼",
                en: "Both Viable · Pick Momentum vs. Stability"
            )
            heroDirect = LocalizedText(
                zhCN: "两条路成算很接近：想拿主动权打开新局面就选「\(optA.zhCN)」；想稳妥把控节奏就选「\(optB.zhCN)」，按内心优先级拍板即可。",
                zhTW: "兩條路成算很接近：想拿主動權打開新局面就選「\(optA.zhTW)」；想穩妥把控節奏就選「\(optB.zhTW)」，按內心優先級拍板即可。",
                en: "Both paths carry similar odds: choose \(optA.en) for fresh initiative, or \(optB.en) for steady control."
            )
            rec = LocalizedText(
                zhCN: "「\(optA.zhCN)」（\(scoreA)%）重在「\(aOut.1.uprightKeywords.zhCN.first ?? "突破")」，「\(optB.zhCN)」（\(scoreB)%）重在「\(bOut.1.uprightKeywords.zhCN.first ?? "稳健")」，按你最看重的一点拍板即可。",
                zhTW: "「\(optA.zhTW)」（\(scoreA)%）重在「\(aOut.1.uprightKeywords.zhTW.first ?? "突破")」，「\(optB.zhTW)」（\(scoreB)%）重在「\(bOut.1.uprightKeywords.zhTW.first ?? "穩健")」，按你最看重的一點拍板即可。",
                en: "\(optA.en) (\(scoreA)%) favors \(aOut.1.uprightKeywords.en.first ?? "momentum"); \(optB.en) (\(scoreB)%) favors \(bOut.1.uprightKeywords.en.first ?? "stability")."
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

        let pathATitle = isGenericAB
            ? LocalizedText(zhCN: "方案 A（第一选择）", zhTW: "方案 A（第一選擇）", en: "Option A (First Choice)")
            : optA
        let pathBTitle = isGenericAB
            ? LocalizedText(zhCN: "方案 B（第二选择）", zhTW: "方案 B（第二選擇）", en: "Option B (Second Choice)")
            : optB

        let comparison = TwoPathComparisonSummary(
            pathATitle: pathATitle,
            pathAScore: scoreA,
            pathASummary: summaryA,
            pathBTitle: pathBTitle,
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
        pairs: [(DrawnCard, TarotCard)],
        promptPlan: QuestionPromptPlan? = nil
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

            let plainTitle = promptPlan?.slotPrompt(at: drawn.positionIndex)?.promptQuestion
                ?? plainSlotRoleTitle(positionKey: pos.key, fallback: pos.title)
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

    // MARK: - 5. Question-Driven Sub-Prompt Generation Engine (Question Group · 问题组)

    private struct PresetDecompositionProfile: Sendable {
        let presetId: String
        let focusSubject: LocalizedText
        let choiceA: LocalizedText?
        let choiceB: LocalizedText?

        init(
            presetId: String,
            focusSubject: LocalizedText,
            choiceA: LocalizedText? = nil,
            choiceB: LocalizedText? = nil
        ) {
            self.presetId = presetId
            self.focusSubject = focusSubject
            self.choiceA = choiceA
            self.choiceB = choiceB
        }
    }

    /// Deterministically decomposes any built-in or user-written question into tailored per-slot sub-questions (`QuestionPromptPlan`).
    /// Serves as the zero-latency offline engine today and the guaranteed fallback when `TarotQuestionPromptGenerating` (AI) is dormant.
    public static func buildQuestionPromptPlan(
        question: String,
        topic: ReadingTopic,
        spread: TarotSpread
    ) -> QuestionPromptPlan {
        let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
        let matchedPreset = matchPresetProfile(for: trimmed)
        let focusSubject = matchedPreset?.focusSubject ?? extractFocusSubject(from: trimmed, topic: topic)

        let resolvedChoices: (choiceA: LocalizedText, choiceB: LocalizedText)?
        if spread.id == .twoPaths {
            resolvedChoices = resolveTwoChoiceOptions(question: trimmed, topic: topic, matchedPreset: matchedPreset)
        } else if let a = matchedPreset?.choiceA, let b = matchedPreset?.choiceB {
            resolvedChoices = (a, b)
        } else {
            resolvedChoices = extractCustomTwoChoicePair(from: trimmed)
        }

        let hasSpecificQuestion = !trimmed.isEmpty
        let slotPrompts: [GeneratedSlotPrompt] = spread.positions.map { position in
            buildSlotPrompt(
                position: position,
                spreadId: spread.id,
                topic: topic,
                hasSpecificQuestion: hasSpecificQuestion,
                focusSubject: focusSubject,
                choices: resolvedChoices,
                presetId: matchedPreset?.presetId
            )
        }

        return QuestionPromptPlan(
            sourceQuestion: trimmed,
            topic: topic,
            spreadId: spread.id,
            focusSubject: focusSubject,
            choiceALabel: resolvedChoices?.choiceA,
            choiceBLabel: resolvedChoices?.choiceB,
            slotPrompts: slotPrompts,
            isAIGenerated: false
        )
    }

    private static func buildSlotPrompt(
        position: SpreadPosition,
        spreadId: SpreadId,
        topic: ReadingTopic,
        hasSpecificQuestion: Bool,
        focusSubject: LocalizedText,
        choices: (choiceA: LocalizedText, choiceB: LocalizedText)?,
        presetId: String?
    ) -> GeneratedSlotPrompt {
        // 1. Two-Path Decision Spread: always use the real extracted/preset options instead of hardcoded "方案 A / B"
        if spreadId == .twoPaths {
            let optA = choices?.choiceA ?? LocalizedText(zhCN: "方案 A", zhTW: "方案 A", en: "Option A")
            let optB = choices?.choiceB ?? LocalizedText(zhCN: "方案 B", zhTW: "方案 B", en: "Option B")
            let isGenericAB = isLiteralOptionABPair(optA, optB)
            let shortA = compactChoiceBadge(optA)
            let shortB = compactChoiceBadge(optB)

            switch position.key {
            case "chooser_core":
                let q = isGenericAB
                    ? LocalizedText(
                        zhCN: "在方案 A 与方案 B 之间，你做选择最不能妥协的底线是什么？",
                        zhTW: "在方案 A 與方案 B 之間，你做選擇最不能妥協的底線是什麼？",
                        en: "Between Option A and Option B, what core bottom line matters most?"
                    )
                    : LocalizedText(
                        zhCN: "在「\(optA.zhCN)」与「\(optB.zhCN)」之间，你最该守住的核心底线是什么？",
                        zhTW: "在「\(optA.zhTW)」與「\(optB.zhTW)」之間，你最該守住的核心底線是什麼？",
                        en: "Between \(optA.en) and \(optB.en), what core priority must you protect?"
                    )
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(zhCN: "决策底线", zhTW: "決策底線", en: "Core Priority"),
                    promptQuestion: q,
                    promptHint: LocalizedText(
                        zhCN: "先锚定你内心真正看重的标准，避免被短期情绪带偏",
                        zhTW: "先錨定你內心真正看重的標準，避免被短期情緒帶偏",
                        en: "Anchors what truly matters before comparing the two choices"
                    )
                )

            case "path_a_process":
                let q = isGenericAB
                    ? LocalizedText(
                        zhCN: "选方案 A · 实际走起来顺不顺、会遇到什么？",
                        zhTW: "選方案 A · 實際走起來順不順、會遇到什麼？",
                        en: "Walking Option A · How smooth is the day-to-day process?"
                    )
                    : LocalizedText(
                        zhCN: "如果选择「\(optA.zhCN)」，推进过程顺不顺、会经历什么？",
                        zhTW: "如果選擇「\(optA.zhTW)」，推進過程順不順、會經歷什麼？",
                        en: "If you choose \(optA.en), how will the day-to-day process unfold?"
                    )
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortA.zhCN)·过程",
                        zhTW: "\(shortA.zhTW)·過程",
                        en: "\(shortA.en) · Flow"
                    ),
                    promptQuestion: q,
                    promptHint: LocalizedText(
                        zhCN: "预演选择「\(optA.zhCN)」后的真实推进节奏与阻力",
                        zhTW: "預演選擇「\(optA.zhTW)」後的真實推進節奏與阻力",
                        en: "Previews real momentum and friction along \(optA.en)"
                    )
                )

            case "path_a_outcome":
                let q = isGenericAB
                    ? LocalizedText(
                        zhCN: "选方案 A · 最后能拿到怎样的实际结果？",
                        zhTW: "選方案 A · 最後能拿到怎樣的實際結果？",
                        en: "Walking Option A · What final outcome does it lead to?"
                    )
                    : LocalizedText(
                        zhCN: "如果选择「\(optA.zhCN)」，最终会迎来怎样的实际结果？",
                        zhTW: "如果選擇「\(optA.zhTW)」，最終會迎來怎樣的實際結果？",
                        en: "If you choose \(optA.en), what actual outcome awaits?"
                    )
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortA.zhCN)·结果",
                        zhTW: "\(shortA.zhTW)·結果",
                        en: "\(shortA.en) · Result"
                    ),
                    promptQuestion: q,
                    promptHint: LocalizedText(
                        zhCN: "看「\(optA.zhCN)」落地后的真实兑现度与结局",
                        zhTW: "看「\(optA.zhTW)」落地後的真實兌現度與結局",
                        en: "Reveals the tangible payoff of \(optA.en)"
                    )
                )

            case "path_b_process":
                let q = isGenericAB
                    ? LocalizedText(
                        zhCN: "选方案 B · 实际走起来顺不顺、会遇到什么？",
                        zhTW: "選方案 B · 實際走起來順不順、會遇到什麼？",
                        en: "Walking Option B · How smooth is the day-to-day process?"
                    )
                    : LocalizedText(
                        zhCN: "如果选择「\(optB.zhCN)」，期间局势与体验会怎么变化？",
                        zhTW: "如果選擇「\(optB.zhTW)」，期間局勢與體驗會怎麼變化？",
                        en: "If you choose \(optB.en), what will the journey feel like?"
                    )
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortB.zhCN)·过程",
                        zhTW: "\(shortB.zhTW)·過程",
                        en: "\(shortB.en) · Flow"
                    ),
                    promptQuestion: q,
                    promptHint: LocalizedText(
                        zhCN: "预演选择「\(optB.zhCN)」后的真实体验与局势变化",
                        zhTW: "預演選擇「\(optB.zhTW)」後的真實體驗與局勢變化",
                        en: "Previews how conditions evolve under \(optB.en)"
                    )
                )

            case "path_b_outcome":
                let q = isGenericAB
                    ? LocalizedText(
                        zhCN: "选方案 B · 最后能拿到怎样的实际结果？",
                        zhTW: "選方案 B · 最後能拿到怎樣的實際結果？",
                        en: "Walking Option B · What final outcome does it lead to?"
                    )
                    : LocalizedText(
                        zhCN: "如果选择「\(optB.zhCN)」，最终会拿到怎样的实际结局？",
                        zhTW: "如果選擇「\(optB.zhTW)」，最終會拿到怎樣的實際結局？",
                        en: "If you choose \(optB.en), where does it ultimately land?"
                    )
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortB.zhCN)·结果",
                        zhTW: "\(shortB.zhTW)·結果",
                        en: "\(shortB.en) · Result"
                    ),
                    promptQuestion: q,
                    promptHint: LocalizedText(
                        zhCN: "看「\(optB.zhCN)」落地后的长远回报与结局",
                        zhTW: "看「\(optB.zhTW)」落地後的長遠回報與結局",
                        en: "Reveals the long-term outcome of \(optB.en)"
                    )
                )

            default:
                break
            }
        }

        // 2. Tailored Preset Overrides for specific high-frequency presets (e.g. career_1, general_1, wealth_1, love_0, growth_0)
        if let presetId,
           let curated = curatedPresetSlotPrompt(presetId: presetId, position: position) {
            return curated
        }

        // 3. Subject-anchored dynamic sub-questions for all 1 / 3 / 5 / 10-card spreads
        let subj = focusSubject
        switch position.key {
        case "daily_core":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "核心提醒", zhTW: "核心提醒", en: "Core Focus"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "围绕「\(subj.zhCN)」，此刻最重要的一句提醒是什么？",
                        zhTW: "圍繞「\(subj.zhTW)」，此刻最重要的一句提醒是什麼？",
                        en: "Regarding \(subj.en), what is the single most important reminder right now?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(zhCN: "一张牌直指当下最该抓住的重点", zhTW: "一張牌直指當下最該抓住的重點", en: "One card pointing straight to your main priority")
            )

        case "yes_no_verdict":
            if let choices, !isLiteralOptionABPair(choices.choiceA, choices.choiceB) {
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(zhCN: "直觉拍板", zhTW: "直覺拍板", en: "Quick Call"),
                    promptQuestion: LocalizedText(
                        zhCN: "在「\(choices.choiceA.zhCN)」与「\(choices.choiceB.zhCN)」之间，当下更该倾向哪一边？",
                        zhTW: "在「\(choices.choiceA.zhTW)」與「\(choices.choiceB.zhTW)」之間，當下更該傾向哪一邊？",
                        en: "Between \(choices.choiceA.en) and \(choices.choiceB.en), which direction is stronger right now?"
                    ),
                    promptHint: LocalizedText(zhCN: "一张牌直给当下更有胜算的倾向与关键动作", zhTW: "一張牌直給當下更有勝算的傾向與關鍵動作", en: "One card giving a direct lean and your best immediate move")
                )
            }
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "直接结论", zhTW: "直接結論", en: "Direct Verdict"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "关于「\(subj.zhCN)」，能不能成、最关键的成败条件是什么？",
                        zhTW: "關於「\(subj.zhTW)」，能不能成、最關鍵的成敗條件是什麼？",
                        en: "For \(subj.en), what is the direct verdict and decisive condition?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(zhCN: "直给倾向结论与眼下最管用的一步", zhTW: "直給傾向結論與眼下最管用的一步", en: "Gives a clear verdict and your highest-leverage action")
            )

        case "past":
            if let choices, !isLiteralOptionABPair(choices.choiceA, choices.choiceB) {
                let shortA = compactChoiceBadge(choices.choiceA)
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortA.zhCN)·利弊",
                        zhTW: "\(shortA.zhTW)·利弊",
                        en: "\(shortA.en) · Outlook"
                    ),
                    promptQuestion: LocalizedText(
                        zhCN: "如果选择「\(choices.choiceA.zhCN)」，核心助力与现实阻力是什么？",
                        zhTW: "如果選擇「\(choices.choiceA.zhTW)」，核心助力與現實阻力是什麼？",
                        en: "If you choose \(choices.choiceA.en), what tailwinds and friction await?"
                    ),
                    promptHint: LocalizedText(zhCN: "评估第一条路径的真实顺风度与代价", zhTW: "評估第一條路徑的真實順風度與代價", en: "Weighs momentum and trade-offs of the first option")
                )
            }
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "深层起因", zhTW: "深層起因", en: "Root Cause"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "围绕「\(subj.zhCN)」，背后的起因与前期基础是什么？",
                        zhTW: "圍繞「\(subj.zhTW)」，背後的起因與前期基礎是什麼？",
                        en: "For \(subj.en), what underlying cause shaped where things stand?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(zhCN: "看清推动当前局面的前因与底层逻辑", zhTW: "看清推動當前局面的前因與底層邏輯", en: "Uncovers the background shaping today's situation")
            )

        case "present":
            if let choices, !isLiteralOptionABPair(choices.choiceA, choices.choiceB) {
                let shortB = compactChoiceBadge(choices.choiceB)
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortB.zhCN)·利弊",
                        zhTW: "\(shortB.zhTW)·利弊",
                        en: "\(shortB.en) · Outlook"
                    ),
                    promptQuestion: LocalizedText(
                        zhCN: "如果选择「\(choices.choiceB.zhCN)」，核心助力与现实阻力是什么？",
                        zhTW: "如果選擇「\(choices.choiceB.zhTW)」，核心助力與現實阻力是什麼？",
                        en: "If you choose \(choices.choiceB.en), what tailwinds and friction await?"
                    ),
                    promptHint: LocalizedText(zhCN: "评估第二条路径的真实顺风度与代价", zhTW: "評估第二條路徑的真實順風度與代價", en: "Weighs momentum and trade-offs of the second option")
                )
            }
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "眼下关键", zhTW: "眼下關鍵", en: "Key Lever"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "针对「\(subj.zhCN)」，你现在最该抓准哪一步关键动作？",
                        zhTW: "針對「\(subj.zhTW)」，你現在最該抓準哪一步關鍵動作？",
                        en: "To move \(subj.en) forward, what key lever matters most right now?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(zhCN: "点出当下最能扭转局面的破局点", zhTW: "點出當下最能扭轉局面的破局點", en: "Pinpoints the single action with the greatest impact now")
            )

        case "future":
            if let choices, !isLiteralOptionABPair(choices.choiceA, choices.choiceB) {
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(zhCN: "拍板方向", zhTW: "拍板方向", en: "Best Direction"),
                    promptQuestion: LocalizedText(
                        zhCN: "综合「\(choices.choiceA.zhCN)」与「\(choices.choiceB.zhCN)」，最终更值得往哪边落子？",
                        zhTW: "綜合「\(choices.choiceA.zhTW)」與「\(choices.choiceB.zhTW)」，最終更值得往哪邊落子？",
                        en: "Weighing \(choices.choiceA.en) against \(choices.choiceB.en), where does the wiser move land?"
                    ),
                    promptHint: LocalizedText(zhCN: "结合两边得失给出最终拍板方向与落地提醒", zhTW: "結合兩邊得失給出最終拍板方向與落地提醒", en: "Synthesizes both sides into a clear decision direction")
                )
            }
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "最终结果", zhTW: "最終結果", en: "Final Outcome"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "顺着关键一步推进，「\(subj.zhCN)」接下来会迎来怎样的结果？",
                        zhTW: "順著關鍵一步推進，「\(subj.zhTW)」接下來會迎來怎樣的結果？",
                        en: "As this unfolds, where is \(subj.en) ultimately heading?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(zhCN: "预判接下来的真实走向与最终落点", zhTW: "預判接下來的真實走向與最終落點", en: "Reveals the realistic trajectory and outcome")
            )

        case "mind":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "思绪卡点", zhTW: "思緒卡點", en: "Mental Knot"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "面对「\(subj.zhCN)」，你脑子里真正放不下的顾虑是什么？",
                        zhTW: "面對「\(subj.zhTW)」，你腦子裡真正放不下的顧慮是什麼？",
                        en: "Around \(subj.en), what thought loop or worry is draining you?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(zhCN: "拆开反复内耗的表层念头与盲区", zhTW: "拆開反覆內耗的表層念頭與盲區", en: "Separates mental noise from actual reality")
            )

        case "body":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "现实行动", zhTW: "現實行動", en: "Real Action"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "想在现实中改善「\(subj.zhCN)」，最管用的落地动作是什么？",
                        zhTW: "想在現實中改善「\(subj.zhTW)」，最管用的落地動作是什麼？",
                        en: "For \(subj.en), what grounded daily action works best?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(zhCN: "给出立刻就能执行、不悬空的现实动作", zhTW: "給出立刻就能執行、不懸空的現實動作", en: "Points to practical steps you can act on immediately")
            )

        case "spirit":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "内心答案", zhTW: "內心答案", en: "True Desire"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "剥开外界干扰后，关于「\(subj.zhCN)」你内心真正渴望什么？",
                        zhTW: "剝開外界干擾後，關於「\(subj.zhTW)」你內心真正渴望什麼？",
                        en: "Beneath external noise, what do you truly want regarding \(subj.en)?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(zhCN: "对齐你心底最真实的直觉与长期价值", zhTW: "對齊你心底最真實的直覺與長期價值", en: "Reconnects you with your genuine inner compass")
            )

        case "your_heart":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "你的状态", zhTW: "你的狀態", en: "Your Side"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "围绕「\(subj.zhCN)」，你在这段关系里的真实状态与期待是什么？",
                        zhTW: "圍繞「\(subj.zhTW)」，你在這段關係裡的真實狀態與期待是什麼？",
                        en: "Regarding \(subj.en), how are you truly showing up in this bond?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(zhCN: "照见你当前的真实投入、防备与需求", zhTW: "照見你當前的真實投入、防備與需求", en: "Reflects your emotional stance and unspoken needs")
            )

        case "partner_heart":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "TA的心意", zhTW: "TA的心意", en: "Their Heart"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "关于「\(subj.zhCN)」，TA 内心深处此刻是怎么看待你的？",
                        zhTW: "關於「\(subj.zhTW)」，TA 內心深處此刻是怎麼看待你的？",
                        en: "Regarding \(subj.en), how do they genuinely feel about you inside?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(zhCN: "摊开对方没有明说的真实态度与顾虑", zhTW: "攤開對方沒有明說的真實態度與顧慮", en: "Surfaces the other person's true attitude beneath words")
            )

        case "bond_core":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "当下默契", zhTW: "當下默契", en: "Chemistry"),
                promptQuestion: LocalizedText(
                    zhCN: "你们两个人现在真实的相处磁场、默契与距离如何？",
                    zhTW: "你們兩個人現在真實的相處磁場、默契與距離如何？",
                    en: "What is the real emotional distance and chemistry between you right now?"
                ),
                promptHint: LocalizedText(zhCN: "评估双方当前的连接热度与互动张力", zhTW: "評估雙方當前的連接熱度與互動張力", en: "Measures current closeness and interaction rhythm")
            )

        case "hidden_challenge":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "核心卡点", zhTW: "核心卡點", en: "Main Block"),
                promptQuestion: LocalizedText(
                    zhCN: "挡在你们之间、最需要优先解开的核心卡点是什么？",
                    zhTW: "擋在你們之間、最需要優先解開的核心卡點是什麼？",
                    en: "What unspoken knot or friction is holding this connection back?"
                ),
                promptHint: LocalizedText(zhCN: "直指最容易引发误会或停滞的关键阻力", zhTW: "直指最容易引發誤會或停滯的關鍵阻力", en: "Highlights the hidden friction that needs clearing")
            )

        case "love_future":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "关系走向", zhTW: "關係走向", en: "Next Trend"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "关于「\(subj.zhCN)」，这段关系接下来的最终走向如何？",
                        zhTW: "關於「\(subj.zhTW)」，這段關係接下來的最終走向如何？",
                        en: "Regarding \(subj.en), where is this relationship heading next?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(zhCN: "看清这段关系后续的发展趋势与落点", zhTW: "看清這段關係後續的發展趨勢與落點", en: "Shows where the connection realistically lands next")
            )

        default:
            // Celtic Cross (cc_*) or custom classic spread positions
            let cleanTitle = stripLeadingNumberPrefix(from: position.title)
            let promptQ = hasSpecificQuestion
                ? LocalizedText(
                    zhCN: "围绕「\(subj.zhCN)」· \(cleanTitle.zhCN)：\(position.description.zhCN)",
                    zhTW: "圍繞「\(subj.zhTW)」· \(cleanTitle.zhTW)：\(position.description.zhTW)",
                    en: "For \(subj.en) · \(cleanTitle.en): \(position.description.en)"
                )
                : plainSlotRoleTitle(positionKey: position.key, fallback: position.title)
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: cleanTitle,
                promptQuestion: promptQ,
                promptHint: position.description
            )
        }
    }

    private static func curatedPresetSlotPrompt(
        presetId: String,
        position: SpreadPosition
    ) -> GeneratedSlotPrompt? {
        switch (presetId, position.key) {
        // general_1: 最近我最需要把握的转机和留意的盲点是什么？
        case ("general_1", "past"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "潜在盲点", zhTW: "潛在盲點", en: "Blind Spot"),
                promptQuestion: LocalizedText(
                    zhCN: "最近我最容易忽略、需要提前留意的盲点是什么？",
                    zhTW: "最近我最容易忽略、需要提前留意的盲點是什麼？",
                    en: "What hidden blind spot should I watch out for right now?"
                ),
                promptHint: LocalizedText(zhCN: "揪出正在悄悄消耗精力的旧惯性", zhTW: "揪出正在悄悄消耗精力的舊慣性", en: "Exposes the overlooked habit draining momentum")
            )
        case ("general_1", "present"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "关键转机", zhTW: "關鍵轉機", en: "Key Opening"),
                promptQuestion: LocalizedText(
                    zhCN: "眼下已经浮现、最值得我一把抓住的关键转机是什么？",
                    zhTW: "眼下已經浮現、最值得我一把抓住的關鍵轉機是什麼？",
                    en: "What emerging opportunity is most worth seizing right now?"
                ),
                promptHint: LocalizedText(zhCN: "锁定当下最具突破价值的窗口", zhTW: "鎖定當下最具突破價值的窗口", en: "Pinpoints the highest-upside opening in front of you")
            )
        case ("general_1", "future"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "把握后结果", zhTW: "把握後結果", en: "Breakthrough"),
                promptQuestion: LocalizedText(
                    zhCN: "避开盲点并抓住转机后，接下来会迎来什么好局面？",
                    zhTW: "避開盲點並抓住轉機後，接下來會迎來什麼好局面？",
                    en: "Once I clear that blind spot and act, what outcome opens up?"
                ),
                promptHint: LocalizedText(zhCN: "看调整发力点后的新局面", zhTW: "看調整發力點後的新局面", en: "Shows the payoff after recalibrating focus")
            )

        // career_1: 当前工作或学业卡在瓶颈，问题根源在哪、该怎么破局？
        case ("career_1", "past"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "瓶颈根源", zhTW: "瓶頸根源", en: "Plateau Root"),
                promptQuestion: LocalizedText(
                    zhCN: "当前工作或学业卡在瓶颈，真正的问题根源出在哪里？",
                    zhTW: "當前工作或學業卡在瓶頸，真正的問題根源出在哪裡？",
                    en: "Why am I hitting this plateau at work or study—what is the true root?"
                ),
                promptHint: LocalizedText(zhCN: "定位让你使不上劲的底层症结", zhTW: "定位讓你使不上勁的底層癥結", en: "Identifies the real bottleneck holding progress back")
            )
        case ("career_1", "present"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "破局抓手", zhTW: "破局抓手", en: "Breakthrough"),
                promptQuestion: LocalizedText(
                    zhCN: "想要打破眼前的瓶颈，现在最该从哪件事切入破局？",
                    zhTW: "想要打破眼前的瓶頸，現在最該從哪件事切入破局？",
                    en: "What concrete lever should I pull right now to break through?"
                ),
                promptHint: LocalizedText(zhCN: "给出最直接有效的破局切入点", zhTW: "給出最直接有效的破局切入點", en: "Reveals your most effective breakthrough move")
            )
        case ("career_1", "future"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "破局走势", zhTW: "破局走勢", en: "Next Stage"),
                promptQuestion: LocalizedText(
                    zhCN: "顺着这个破局方向推进，工作或学业会迎来怎样的转机？",
                    zhTW: "順著這個破局方向推進，工作或學業會迎來怎樣的轉機？",
                    en: "After applying this shift, how will my work or study trajectory open up?"
                ),
                promptHint: LocalizedText(zhCN: "预判跨过瓶颈后的新阶段成果", zhTW: "預判跨過瓶頸後的新階段成果", en: "Shows the momentum waiting past the plateau")
            )

        // wealth_1: 近期我的财运整体走势如何？有什么增收机会或破财隐患？
        case ("wealth_1", "past"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "破财隐患", zhTW: "破財隱患", en: "Leak Risk"),
                promptQuestion: LocalizedText(
                    zhCN: "近期财务上最需要捂紧钱包、提前避开的破财隐患是什么？",
                    zhTW: "近期財務上最需要捂緊錢包、提前避開的破財隱患是什麼？",
                    en: "What financial leak or hidden risk should I guard against right now?"
                ),
                promptHint: LocalizedText(zhCN: "排查冲动支出或高风险损耗点", zhTW: "排查衝動支出或高風險損耗點", en: "Flags avoidable drains on your resources")
            )
        case ("wealth_1", "present"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "增收机会", zhTW: "增收機會", en: "Income Upside"),
                promptQuestion: LocalizedText(
                    zhCN: "眼下最值得发力把握的增收机会或进账突破口在哪里？",
                    zhTW: "眼下最值得發力把握的增收機會或進帳突破口在哪裡？",
                    en: "Where does my strongest income opportunity or upside sit right now?"
                ),
                promptHint: LocalizedText(zhCN: "锁定最容易带来正回报的发力方向", zhTW: "鎖定最容易帶來正回報的發力方向", en: "Highlights the best avenue for growing income")
            )
        case ("wealth_1", "future"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "财运走势", zhTW: "財運走勢", en: "Money Trend"),
                promptQuestion: LocalizedText(
                    zhCN: "做好攻守平衡后，近期整体财运最终会走向怎样的状态？",
                    zhTW: "做好攻守平衡後，近期整體財運最終會走向怎樣的狀態？",
                    en: "How will my overall financial trend land over the coming period?"
                ),
                promptHint: LocalizedText(zhCN: "看清近期现金流与收益的整体落点", zhTW: "看清近期現金流與收益的整體落點", en: "Projects your upcoming financial stability and flow")
            )

        default:
            return nil
        }
    }

    // MARK: - Preset Catalog Lookup & Natural-Language Clause Extraction

    private static let presetProfiles: [PresetDecompositionProfile] = [
        PresetDecompositionProfile(
            presetId: "general_0",
            focusSubject: LocalizedText(zhCN: "心里挂念的这件事", zhTW: "心裡掛念的這件事", en: "the matter on your mind")
        ),
        PresetDecompositionProfile(
            presetId: "general_1",
            focusSubject: LocalizedText(zhCN: "近期转机与盲点", zhTW: "近期轉機與盲點", en: "upcoming opportunity & blind spot")
        ),
        PresetDecompositionProfile(
            presetId: "general_2",
            focusSubject: LocalizedText(zhCN: "未来一个月精力重心", zhTW: "未來一個月精力重心", en: "next month's energy focus")
        ),
        PresetDecompositionProfile(
            presetId: "general_3",
            focusSubject: LocalizedText(zhCN: "眼前的处境", zhTW: "眼前的處境", en: "your current situation")
        ),
        PresetDecompositionProfile(
            presetId: "love_0",
            focusSubject: LocalizedText(zhCN: "TA 的真心与关系卡点", zhTW: "TA 的真心與關係卡點", en: "their true feelings & core block")
        ),
        PresetDecompositionProfile(
            presetId: "love_1",
            focusSubject: LocalizedText(zhCN: "这段关系能否更进一步", zhTW: "這段關係能否更進一步", en: "whether our connection grows closer")
        ),
        PresetDecompositionProfile(
            presetId: "love_2",
            focusSubject: LocalizedText(zhCN: "主动联系与保持距离的取舍", zhTW: "主動聯繫與保持距離的取捨", en: "reaching out vs. giving space"),
            choiceA: LocalizedText(zhCN: "主动联系推进", zhTW: "主動聯繫推進", en: "Reach Out Proactively"),
            choiceB: LocalizedText(zhCN: "保持距离观察", zhTW: "保持距離觀察", en: "Give Space & Observe")
        ),
        PresetDecompositionProfile(
            presetId: "love_3",
            focusSubject: LocalizedText(zhCN: "近期正缘感情机会", zhTW: "近期正緣感情機會", en: "a worthwhile romantic opportunity")
        ),
        PresetDecompositionProfile(
            presetId: "career_0",
            focusSubject: LocalizedText(zhCN: "准备中的面试/考试/项目", zhTW: "準備中的面試/考試/項目", en: "your interview, exam, or key project")
        ),
        PresetDecompositionProfile(
            presetId: "career_1",
            focusSubject: LocalizedText(zhCN: "工作或学业瓶颈破局", zhTW: "工作或學業瓶頸破局", en: "breaking through your work/study plateau")
        ),
        PresetDecompositionProfile(
            presetId: "career_2",
            focusSubject: LocalizedText(zhCN: "跳槽新机会与留守现岗", zhTW: "跳槽新機會與留守現崗", en: "switching roles vs. staying"),
            choiceA: LocalizedText(zhCN: "尝试新工作机会", zhTW: "嘗試新工作機會", en: "Pursue New Move"),
            choiceB: LocalizedText(zhCN: "留在现有岗位", zhTW: "留在現有崗位", en: "Stay in Current Role")
        ),
        PresetDecompositionProfile(
            presetId: "career_3",
            focusSubject: LocalizedText(zhCN: "未来三个月职场关键", zhTW: "未來三個月職場關鍵", en: "next three months' career priority")
        ),
        PresetDecompositionProfile(
            presetId: "wealth_0",
            focusSubject: LocalizedText(zhCN: "眼前的投入、合作或支出", zhTW: "眼前的投入、合作或支出", en: "this investment or major expense")
        ),
        PresetDecompositionProfile(
            presetId: "wealth_1",
            focusSubject: LocalizedText(zhCN: "近期财运增收与隐患", zhTW: "近期財運增收與隱患", en: "upcoming money flow & risk")
        ),
        PresetDecompositionProfile(
            presetId: "wealth_2",
            focusSubject: LocalizedText(zhCN: "稳健储蓄与开拓副业渠道", zhTW: "穩健儲蓄與開拓副業渠道", en: "conservative saving vs. side income"),
            choiceA: LocalizedText(zhCN: "稳健守成储蓄", zhTW: "穩健守成儲蓄", en: "Conservative Saving"),
            choiceB: LocalizedText(zhCN: "开拓副业渠道", zhTW: "開拓副業渠道", en: "Launch Side Channel")
        ),
        PresetDecompositionProfile(
            presetId: "wealth_3",
            focusSubject: LocalizedText(zhCN: "调整财务规划稳住收入", zhTW: "調整財務規劃穩住收入", en: "easing pressure & stabilizing income")
        ),
        PresetDecompositionProfile(
            presetId: "decision_0",
            focusSubject: LocalizedText(zhCN: "方案 A 与方案 B 的抉择", zhTW: "方案 A 與方案 B 的抉擇", en: "Option A vs. Option B"),
            choiceA: LocalizedText(zhCN: "方案 A", zhTW: "方案 A", en: "Option A"),
            choiceB: LocalizedText(zhCN: "方案 B", zhTW: "方案 B", en: "Option B")
        ),
        PresetDecompositionProfile(
            presetId: "decision_1",
            focusSubject: LocalizedText(zhCN: "眼前之事的进退时机", zhTW: "眼前之事的進退時機", en: "acting decisively vs. waiting"),
            choiceA: LocalizedText(zhCN: "果断出手推进", zhTW: "果斷出手推進", en: "Take Decisive Action"),
            choiceB: LocalizedText(zhCN: "暂缓等待时机", zhTW: "暫緩等待時機", en: "Pause for Timing")
        ),
        PresetDecompositionProfile(
            presetId: "decision_2",
            focusSubject: LocalizedText(zhCN: "继续坚持与放手止损", zhTW: "繼續堅持與放手止損", en: "keeping at it vs. letting go"),
            choiceA: LocalizedText(zhCN: "继续坚持投入", zhTW: "繼續堅持投入", en: "Keep Investing"),
            choiceB: LocalizedText(zhCN: "及时放手止损", zhTW: "及時放手止損", en: "Let Go Cleanly")
        ),
        PresetDecompositionProfile(
            presetId: "decision_3",
            focusSubject: LocalizedText(zhCN: "顺着内心做出改变", zhTW: "順著內心做出改變", en: "following your gut to make a change"),
            choiceA: LocalizedText(zhCN: "顺着内心改变", zhTW: "順著內心改變", en: "Make the Change"),
            choiceB: LocalizedText(zhCN: "维持现状", zhTW: "維持現狀", en: "Stay Put")
        ),
        PresetDecompositionProfile(
            presetId: "growth_0",
            focusSubject: LocalizedText(zhCN: "缓解近期焦虑与内耗", zhTW: "緩解近期焦慮與內耗", en: "easing anxiety & restoring calm")
        ),
        PresetDecompositionProfile(
            presetId: "growth_1",
            focusSubject: LocalizedText(zhCN: "当下困扰背后的提醒", zhTW: "當下困擾背後的提醒", en: "the lesson inside your current struggle")
        ),
        PresetDecompositionProfile(
            presetId: "growth_2",
            focusSubject: LocalizedText(zhCN: "被忽略的内在破局优势", zhTW: "被忽略的內在破局優勢", en: "your overlooked inner strength")
        ),
        PresetDecompositionProfile(
            presetId: "growth_3",
            focusSubject: LocalizedText(zhCN: "想法、行动与内心渴望对齐", zhTW: "想法、行動與內心渴望對齊", en: "realigning thoughts, actions & heart")
        ),
    ]

    private static func normalizeForPresetMatch(_ text: String) -> String {
        text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: "？", with: "")
            .replacingOccurrences(of: "?", with: "")
            .replacingOccurrences(of: "。", with: "")
            .replacingOccurrences(of: ".", with: "")
    }

    private static func matchPresetProfile(for question: String) -> PresetDecompositionProfile? {
        let normalized = normalizeForPresetMatch(question)
        guard !normalized.isEmpty else { return nil }

        for topic in ReadingTopic.allCases {
            for template in presetQuestions(for: topic) {
                let candidates = [
                    normalizeForPresetMatch(template.question.zhCN),
                    normalizeForPresetMatch(template.question.zhTW),
                    normalizeForPresetMatch(template.question.en),
                ]
                if candidates.contains(normalized) {
                    return presetProfiles.first(where: { $0.presetId == template.id })
                }
            }
        }
        return nil
    }

    private static func resolveTwoChoiceOptions(
        question: String,
        topic: ReadingTopic,
        matchedPreset: PresetDecompositionProfile? = nil
    ) -> (choiceA: LocalizedText, choiceB: LocalizedText) {
        let preset = matchedPreset ?? matchPresetProfile(for: question)
        if let a = preset?.choiceA, let b = preset?.choiceB {
            return (a, b)
        }

        if let extracted = extractCustomTwoChoicePair(from: question) {
            return extracted
        }

        let lowered = question.lowercased()
        let mentionsLiteralAB = lowered.contains("方案a") || lowered.contains("方案 a")
            || lowered.contains("option a") || lowered.contains("path a")
        if (question.isEmpty && topic == .decision) || mentionsLiteralAB {
            return (
                LocalizedText(zhCN: "方案 A", zhTW: "方案 A", en: "Option A"),
                LocalizedText(zhCN: "方案 B", zhTW: "方案 B", en: "Option B")
            )
        }

        // Non-binary custom question paired with 5-card comparison depth: contrast active push vs. steady observation
        switch topic {
        case .love:
            return (
                LocalizedText(zhCN: "主动靠近推进", zhTW: "主動靠近推進", en: "Step Closer Actively"),
                LocalizedText(zhCN: "留出空间观望", zhTW: "留出空間觀望", en: "Give Space & Observe")
            )
        case .career:
            return (
                LocalizedText(zhCN: "主动突破求变", zhTW: "主動突破求變", en: "Push for Change"),
                LocalizedText(zhCN: "稳扎稳打蓄力", zhTW: "穩紮穩打蓄力", en: "Consolidate Steadily")
            )
        case .wealth:
            return (
                LocalizedText(zhCN: "积极投入拓展", zhTW: "積極投入拓展", en: "Actively Expand"),
                LocalizedText(zhCN: "稳健保守求稳", zhTW: "穩健保守求穩", en: "Conserve & Hold")
            )
        case .general, .decision, .growth:
            return (
                LocalizedText(zhCN: "果断出手推进", zhTW: "果斷出手推進", en: "Act Decisively Now"),
                LocalizedText(zhCN: "暂缓稳守观望", zhTW: "暫緩穩守觀望", en: "Pause & Observe")
            )
        }
    }

    private static func isLiteralOptionABPair(_ a: LocalizedText, _ b: LocalizedText) -> Bool {
        let normA = a.zhCN.replacingOccurrences(of: " ", with: "").lowercased()
        let normB = b.zhCN.replacingOccurrences(of: " ", with: "").lowercased()
        let normAEN = a.en.replacingOccurrences(of: " ", with: "").lowercased()
        let normBEN = b.en.replacingOccurrences(of: " ", with: "").lowercased()
        return (normA == "方案a" && normB == "方案b") || (normAEN == "optiona" && normBEN == "optionb")
    }

    private static func compactChoiceBadge(_ text: LocalizedText) -> LocalizedText {
        LocalizedText(
            zhCN: truncateClause(text.zhCN, maxCount: 7),
            zhTW: truncateClause(text.zhTW, maxCount: 7),
            en: truncateEnglishClause(text.en, maxWords: 3, maxChars: 20)
        )
    }

    private static func truncateClause(_ value: String, maxCount: Int) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count > maxCount else { return trimmed }
        return String(trimmed.prefix(maxCount))
    }

    private static func truncateEnglishClause(_ value: String, maxWords: Int, maxChars: Int) -> String {
        let words = value.split(separator: " ")
        let joined = words.prefix(maxWords).joined(separator: " ")
        if joined.count <= maxChars {
            return joined
        }
        return String(joined.prefix(maxChars)).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func extractCustomTwoChoicePair(
        from question: String
    ) -> (choiceA: LocalizedText, choiceB: LocalizedText)? {
        let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let lowered = trimmed.lowercased()
        if lowered.contains("方案a") || lowered.contains("方案 a") || lowered.contains("option a") {
            return (
                LocalizedText(zhCN: "方案 A", zhTW: "方案 A", en: "Option A"),
                LocalizedText(zhCN: "方案 B", zhTW: "方案 B", en: "Option B")
            )
        }

        // 1. CJK binary connectors ("还是", "還是", "或者", "抑或", "或是")
        let cjkConnectors = ["还是", "還是", "或者", "抑或", "或是"]
        for connector in cjkConnectors {
            if let range = trimmed.range(of: connector) {
                let rawLeft = String(trimmed[..<range.lowerBound])
                let rawRight = String(trimmed[range.upperBound...])
                let cleanA = cleanCJKChoiceClauseA(rawLeft)
                let cleanB = cleanCJKChoiceClauseB(rawRight)
                if cleanA.count >= 2, cleanB.count >= 2,
                   cleanA.count <= 20, cleanB.count <= 20,
                   cleanA != cleanB {
                    return (
                        LocalizedText(zhCN: cleanA, zhTW: cleanA, en: cleanA),
                        LocalizedText(zhCN: cleanB, zhTW: cleanB, en: cleanB)
                    )
                }
            }
        }

        // 2. English binary connectors (" vs. ", " vs ", " versus ", " or ")
        let englishConnectors = [" vs. ", " vs ", " versus ", " or "]
        for connector in englishConnectors {
            if let range = trimmed.range(of: connector, options: [.caseInsensitive]) {
                let rawLeft = String(trimmed[..<range.lowerBound])
                let rawRight = String(trimmed[range.upperBound...])
                let cleanA = cleanEnglishChoiceClauseA(rawLeft)
                let cleanB = cleanEnglishChoiceClauseB(rawRight)
                if cleanA.count >= 2, cleanB.count >= 2,
                   cleanA.count <= 40, cleanB.count <= 40,
                   cleanA.lowercased() != cleanB.lowercased() {
                    return (
                        LocalizedText(zhCN: cleanA, zhTW: cleanA, en: cleanA),
                        LocalizedText(zhCN: cleanB, zhTW: cleanB, en: cleanB)
                    )
                }
            }
        }

        return nil
    }

    private static func cleanCJKChoiceClauseA(_ raw: String) -> String {
        let trimPunct = CharacterSet.whitespacesAndNewlines.union(
            CharacterSet(charactersIn: "，,、；;：:？?。!！「」\"'（）()")
        )
        var clause = raw.trimmingCharacters(in: trimPunct)
        let clauseDelimiters = CharacterSet(charactersIn: "，,；;：:。！？!?")
        if let lastPart = clause.components(separatedBy: clauseDelimiters).last(where: { !$0.trimmingCharacters(in: trimPunct).isEmpty }) {
            clause = lastPart.trimmingCharacters(in: trimPunct)
        }

        let prefixes = [
            "现阶段我是该", "現階段我是該", "我现在是该", "我現在是該", "我现在该", "我現在該",
            "接下来我是该", "接下來我是該", "到底我是该", "究竟我是该",
            "我是应该", "我是應該", "我是不是该", "我是不是該", "我是该", "我是該",
            "我应该", "我應該", "我要不要", "该不该", "該不該", "要不要",
            "现在该", "現在該", "现阶段该", "現階段該", "我该", "我該",
            "到底该", "到底該", "究竟该", "究竟該", "是该", "是該", "是先",
            "应该", "應該", "选择", "選擇", "该", "該",
        ]
        for prefix in prefixes where clause.hasPrefix(prefix) {
            let candidate = String(clause.dropFirst(prefix.count)).trimmingCharacters(in: trimPunct)
            if candidate.count >= 2 {
                clause = candidate
                break
            }
        }

        let suffixes = ["比较好", "比較好", "更好", "好呢", "呢", "吗", "嗎", "吧"]
        for suffix in suffixes where clause.hasSuffix(suffix) {
            let candidate = String(clause.dropLast(suffix.count)).trimmingCharacters(in: trimPunct)
            if candidate.count >= 2 {
                clause = candidate
                break
            }
        }
        return clause
    }

    private static func cleanCJKChoiceClauseB(_ raw: String) -> String {
        let trimPunct = CharacterSet.whitespacesAndNewlines.union(
            CharacterSet(charactersIn: "，,、；;：:？?。!！「」\"'（）()—-")
        )
        var clause = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let stopDelimiters = CharacterSet(charactersIn: "，,；;？?。！!—")
        if let firstPart = clause.components(separatedBy: stopDelimiters).first {
            clause = firstPart.trimmingCharacters(in: trimPunct)
        }

        let prefixes = ["应该", "應該", "该", "該", "选择", "選擇", "去选", "去選"]
        for prefix in prefixes where clause.hasPrefix(prefix) {
            let candidate = String(clause.dropFirst(prefix.count)).trimmingCharacters(in: trimPunct)
            if candidate.count >= 2 {
                clause = candidate
                break
            }
        }

        let trailingEvaluations = [
            "哪条路发展更好", "哪條路發展更好", "哪条路更适合我", "哪條路更適合我",
            "哪个更适合我", "哪個更適合我", "哪边更好", "哪邊更好", "哪个更好", "哪個更好",
            "更适合我", "更適合我", "发展更好", "發展更好", "比较好", "比較好",
            "更划算", "更稳妥", "更穩妥", "更好呢", "更好吗", "更好嗎", "更好",
            "好一些", "好一点", "好一點", "合适", "合適", "好呢", "呢", "吗", "嗎", "吧",
        ]
        for suffix in trailingEvaluations where clause.hasSuffix(suffix) {
            let candidate = String(clause.dropLast(suffix.count)).trimmingCharacters(in: trimPunct)
            if candidate.count >= 2 {
                clause = candidate
                break
            }
        }
        return clause
    }

    private static func cleanEnglishChoiceClauseA(_ raw: String) -> String {
        let trimPunct = CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: ",;:?.!\"'—-"))
        var clause = raw.trimmingCharacters(in: trimPunct)
        if let lastComma = clause.components(separatedBy: ",").last {
            let trimmedLast = lastComma.trimmingCharacters(in: trimPunct)
            if trimmedLast.count >= 3 {
                clause = trimmedLast
            }
        }
        let lower = clause.lowercased()
        let prefixes = [
            "between ", "should i ", "shall i ", "do i ", "would it be better to ",
            "is it better to ", "whether to ", "whether i should ", "can i ",
        ]
        for prefix in prefixes where lower.hasPrefix(prefix) {
            let dropped = String(clause.dropFirst(prefix.count)).trimmingCharacters(in: trimPunct)
            if dropped.count >= 2 {
                clause = dropped
                break
            }
        }
        return capitalizeFirstLetter(clause)
    }

    private static func cleanEnglishChoiceClauseB(_ raw: String) -> String {
        let trimPunct = CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: ",;:?.!\"'—-"))
        var clause = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        for sep in ["—", " - ", ",", "?", ".", ";"] {
            if let first = clause.components(separatedBy: sep).first {
                clause = first
            }
        }
        clause = clause.trimmingCharacters(in: trimPunct)
        let lower = clause.lowercased()
        let suffixes = [
            " right now", " for better results", " long-term", " long term",
            " better", " instead",
        ]
        for suffix in suffixes where lower.hasSuffix(suffix) {
            let candidate = String(clause.dropLast(suffix.count)).trimmingCharacters(in: trimPunct)
            if candidate.count >= 3 {
                clause = candidate
                break
            }
        }
        return capitalizeFirstLetter(clause)
    }

    private static func capitalizeFirstLetter(_ value: String) -> String {
        guard let first = value.first else { return value }
        return String(first).uppercased() + value.dropFirst()
    }

    private static func extractFocusSubject(from question: String, topic: ReadingTopic) -> LocalizedText {
        let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return resolveDisplayQuestion(trimmed: "", topic: topic)
        }

        let punct = CharacterSet.whitespacesAndNewlines.union(
            CharacterSet(charactersIn: "？?。！!，,；;：:「」\"'")
        )
        var core = trimmed.trimmingCharacters(in: punct)

        // Take the most informative leading clause if the second clause is purely an interrogative tail
        let parts = core.components(separatedBy: CharacterSet(charactersIn: "，,？?；;")).map {
            $0.trimmingCharacters(in: punct)
        }.filter { !$0.isEmpty }

        if let first = parts.first, first.count >= 4 {
            let tailTokens = [
                "能不能", "会不会", "會不會", "该怎么", "該怎麼", "如何", "怎么", "怎麼",
                "什么", "什麼", "好吗", "好嗎", "顺利吗", "順利嗎", "结果如何", "結果如何",
            ]
            if parts.count >= 2 {
                let second = parts[1]
                if tailTokens.contains(where: { second.contains($0) }) || first.count >= 7 {
                    core = first
                }
            }
        }

        let leadingFillers = ["请问", "請問", "我想问", "我想問", "想问一下", "想問一下", "关于", "關於", "帮我看看", "幫我看看"]
        for filler in leadingFillers where core.hasPrefix(filler) {
            let candidate = String(core.dropFirst(filler.count)).trimmingCharacters(in: punct)
            if candidate.count >= 3 {
                core = candidate
                break
            }
        }

        let trailingInterrogatives = [
            "接下来会顺利解决吗", "接下來會順利解決嗎", "会顺利吗", "會順利嗎",
            "能拿到理想结果吗", "能拿到理想結果嗎", "能成功吗", "能成功嗎",
            "值得现在推进吗", "值得現在推進嗎", "能更进一步吗", "能更進一步嗎",
            "怎么样", "怎麼樣", "好不好", "可以吗", "可以嗎", "吗", "嗎", "呢",
        ]
        for suffix in trailingInterrogatives where core.hasSuffix(suffix) {
            let candidate = String(core.dropLast(suffix.count)).trimmingCharacters(in: punct)
            if candidate.count >= 3 {
                core = candidate
                break
            }
        }

        if core.count > 18 {
            core = String(core.prefix(18))
        }
        return LocalizedText(zhCN: core, zhTW: core, en: core)
    }

    private static func stripLeadingNumberPrefix(from title: LocalizedText) -> LocalizedText {
        func clean(_ s: String) -> String {
            if let range = s.range(of: "·") {
                return String(s[range.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
            }
            return s
        }
        return LocalizedText(zhCN: clean(title.zhCN), zhTW: clean(title.zhTW), en: clean(title.en))
    }
}

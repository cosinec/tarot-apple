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

    /// Short chip label for the question picker, so long questions don't crowd the input area.
    public var sanctuaryChipLabel: LocalizedText {
        switch id {
        case "general_0":
            return LocalizedText(zhCN: "会顺利吗", zhTW: "會順利嗎", en: "Will it work out?")
        case "general_1":
            return LocalizedText(zhCN: "近期机会和坑", zhTW: "近期機會和坑", en: "Chances and pitfalls")
        case "general_2":
            return LocalizedText(zhCN: "下个月重点", zhTW: "下個月重點", en: "Next month's focus")
        case "general_3":
            return LocalizedText(zhCN: "眼下要注意什么", zhTW: "眼下要注意什麼", en: "What to watch now")
        case "love_0":
            return LocalizedText(zhCN: "TA 怎么看我", zhTW: "TA 怎麼看我", en: "How they see me")
        case "love_1":
            return LocalizedText(zhCN: "这段感情还有机会吗", zhTW: "這段感情還有機會嗎", en: "Is there still a chance?")
        case "love_2":
            return LocalizedText(zhCN: "主动还是等", zhTW: "主動還是等", en: "Reach out or wait")
        case "love_3":
            return LocalizedText(zhCN: "近期有新缘分吗", zhTW: "近期有新緣分嗎", en: "New connection soon?")
        case "career_0":
            return LocalizedText(zhCN: "面试项目能成吗", zhTW: "面試專案能成嗎", en: "Will it go well?")
        case "career_1":
            return LocalizedText(zhCN: "卡住了怎么办", zhTW: "卡住了怎麼辦", en: "Stuck. Now what?")
        case "career_2":
            return LocalizedText(zhCN: "跳槽还是留", zhTW: "跳槽還是留", en: "Switch or stay?")
        case "career_3":
            return LocalizedText(zhCN: "近期职场重点", zhTW: "近期職場重點", en: "Career focus now")
        case "wealth_0":
            return LocalizedText(zhCN: "这笔钱值得吗", zhTW: "這筆錢值得嗎", en: "Worth the money?")
        case "wealth_1":
            return LocalizedText(zhCN: "近期财运和风险", zhTW: "近期財運和風險", en: "Money outlook and risk")
        case "wealth_2":
            return LocalizedText(zhCN: "存钱还是做副业", zhTW: "存錢還是做副業", en: "Save or side income?")
        case "wealth_3":
            return LocalizedText(zhCN: "手头紧怎么办", zhTW: "手頭緊怎麼辦", en: "Money's tight")
        case "decision_0":
            return LocalizedText(zhCN: "方案 A 还是 B", zhTW: "方案 A 還是 B", en: "Option A or B?")
        case "decision_1":
            return LocalizedText(zhCN: "现在动还是等", zhTW: "現在動還是等", en: "Act now or wait?")
        case "decision_2":
            return LocalizedText(zhCN: "坚持还是放手", zhTW: "堅持還是放手", en: "Keep going or let go?")
        case "decision_3":
            return LocalizedText(zhCN: "现在改变好吗", zhTW: "現在改變好嗎", en: "Change now?")
        case "growth_0":
            return LocalizedText(zhCN: "总是焦虑怎么办", zhTW: "總是焦慮怎麼辦", en: "Always anxious")
        case "growth_1":
            return LocalizedText(zhCN: "卡住的原因", zhTW: "卡住的原因", en: "What it's teaching me")
        case "growth_2":
            return LocalizedText(zhCN: "我的优势", zhTW: "我的優勢", en: "My strengths")
        case "growth_3":
            return LocalizedText(zhCN: "想法和行动对上", zhTW: "想法和行動對上", en: "Thinking vs. doing")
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

/// Question-first divination planner and plain-language answer synthesizer designed for users with zero Tarot background.
public enum QuestionDivinationAdvisor {

    // MARK: - 1. Everyday Question Templates per Topic

    public static func presetQuestions(for topic: ReadingTopic) -> [PresetQuestionTemplate] {
        switch topic {
        case .general:
            return [
                PresetQuestionTemplate(
                    id: "general_0",
                    topic: .general,
                    tag: LocalizedText(zhCN: "会不会顺", zhTW: "會不會順", en: "Will it work out"),
                    question: LocalizedText(
                        zhCN: "心里一直挂着的这件事，最后能顺利解决吗？",
                        zhTW: "心裡一直掛著的這件事，最後能順利解決嗎？",
                        en: "Will the thing that has been on my mind work out in the end?"
                    ),
                    recommendedDepth: .quickOne
                ),
                PresetQuestionTemplate(
                    id: "general_1",
                    topic: .general,
                    tag: LocalizedText(zhCN: "机会和坑", zhTW: "機會和坑", en: "Chances and pitfalls"),
                    question: LocalizedText(
                        zhCN: "最近有什么机会要抓，有什么坑要躲？",
                        zhTW: "最近有什麼機會要抓，有什麼坑要躲？",
                        en: "What opportunity should I grab lately, and what pitfall should I avoid?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "general_2",
                    topic: .general,
                    tag: LocalizedText(zhCN: "下个月", zhTW: "下個月", en: "Next month"),
                    question: LocalizedText(
                        zhCN: "接下来一个月，精力放在哪件事上最划算？",
                        zhTW: "接下來一個月，精力放在哪件事上最划算？",
                        en: "Where should I put my energy over the next month to get the best return?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "general_3",
                    topic: .general,
                    tag: LocalizedText(zhCN: "眼下提醒", zhTW: "眼下提醒", en: "Right now"),
                    question: LocalizedText(
                        zhCN: "我现在最需要注意什么？",
                        zhTW: "我現在最需要注意什麼？",
                        en: "What do I most need to pay attention to right now?"
                    ),
                    recommendedDepth: .quickOne
                ),
            ]

        case .love:
            return [
                PresetQuestionTemplate(
                    id: "love_0",
                    topic: .love,
                    tag: LocalizedText(zhCN: "TA 的想法", zhTW: "TA 的想法", en: "What they think"),
                    question: LocalizedText(
                        zhCN: "TA 心里是怎么看我的？我们卡在哪里？",
                        zhTW: "TA 心裡是怎麼看我的？我們卡在哪裡？",
                        en: "What do they really think of me, and what's holding us back?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "love_1",
                    topic: .love,
                    tag: LocalizedText(zhCN: "关系走向", zhTW: "關係走向", en: "Where it's going"),
                    question: LocalizedText(
                        zhCN: "这段感情还有机会吗？",
                        zhTW: "這段感情還有機會嗎？",
                        en: "Does this relationship still have a chance?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "love_2",
                    topic: .love,
                    tag: LocalizedText(zhCN: "主动还是等", zhTW: "主動還是等", en: "Reach out or wait"),
                    question: LocalizedText(
                        zhCN: "现在该主动找 TA，还是先等等？",
                        zhTW: "現在該主動找 TA，還是先等等？",
                        en: "Should I reach out now, or wait a little?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "love_3",
                    topic: .love,
                    tag: LocalizedText(zhCN: "新缘分", zhTW: "新緣分", en: "New connection"),
                    question: LocalizedText(
                        zhCN: "最近会遇到让我心动的人吗？",
                        zhTW: "最近會遇到讓我心動的人嗎？",
                        en: "Will I meet someone who really catches my interest soon?"
                    ),
                    recommendedDepth: .quickOne
                ),
            ]

        case .career:
            return [
                PresetQuestionTemplate(
                    id: "career_0",
                    topic: .career,
                    tag: LocalizedText(zhCN: "能不能成", zhTW: "能不能成", en: "Will it work"),
                    question: LocalizedText(
                        zhCN: "我正在准备的面试或项目，能成吗？",
                        zhTW: "我正在準備的面試或專案，能成嗎？",
                        en: "Will the interview or project I'm preparing for go well?"
                    ),
                    recommendedDepth: .quickOne
                ),
                PresetQuestionTemplate(
                    id: "career_1",
                    topic: .career,
                    tag: LocalizedText(zhCN: "卡住了", zhTW: "卡住了", en: "Stuck"),
                    question: LocalizedText(
                        zhCN: "工作或学业卡住了，问题出在哪，怎么破？",
                        zhTW: "工作或學業卡住了，問題出在哪，怎麼破？",
                        en: "I'm stuck at work or school. Where's the problem, and how do I get past it?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "career_2",
                    topic: .career,
                    tag: LocalizedText(zhCN: "跳槽还是留", zhTW: "跳槽還是留", en: "Switch or stay"),
                    question: LocalizedText(
                        zhCN: "跳槽还是留在现在的岗位？",
                        zhTW: "跳槽還是留在現在的崗位？",
                        en: "Should I switch jobs or stay where I am?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "career_3",
                    topic: .career,
                    tag: LocalizedText(zhCN: "接下来三个月", zhTW: "接下來三個月", en: "Next 3 months"),
                    question: LocalizedText(
                        zhCN: "接下来三个月，职场上最该盯住什么？",
                        zhTW: "接下來三個月，職場上最該盯住什麼？",
                        en: "What should I focus on at work over the next three months?"
                    ),
                    recommendedDepth: .storyThree
                ),
            ]

        case .wealth:
            return [
                PresetQuestionTemplate(
                    id: "wealth_0",
                    topic: .wealth,
                    tag: LocalizedText(zhCN: "值不值", zhTW: "值不值", en: "Worth it?"),
                    question: LocalizedText(
                        zhCN: "这笔钱现在花或投，值得吗？",
                        zhTW: "這筆錢現在花或投，值得嗎？",
                        en: "Is it worth spending or investing this money right now?"
                    ),
                    recommendedDepth: .quickOne
                ),
                PresetQuestionTemplate(
                    id: "wealth_1",
                    topic: .wealth,
                    tag: LocalizedText(zhCN: "进账和漏财", zhTW: "進帳和漏財", en: "Income and leaks"),
                    question: LocalizedText(
                        zhCN: "最近钱上有什么机会，又有什么要防的？",
                        zhTW: "最近錢上有什麼機會，又有什麼要防的？",
                        en: "What money opportunity is coming up, and what should I guard against?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "wealth_2",
                    topic: .wealth,
                    tag: LocalizedText(zhCN: "存钱还是副业", zhTW: "存錢還是副業", en: "Save or side income"),
                    question: LocalizedText(
                        zhCN: "先稳稳存钱，还是试着做副业？",
                        zhTW: "先穩穩存錢，還是試著做副業？",
                        en: "Should I save steadily, or try a side income?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "wealth_3",
                    topic: .wealth,
                    tag: LocalizedText(zhCN: "手头紧", zhTW: "手頭緊", en: "Cash is tight"),
                    question: LocalizedText(
                        zhCN: "手头紧，怎么调整才能缓过来？",
                        zhTW: "手頭緊，怎麼調整才能緩過來？",
                        en: "Money's tight. What should I change to get back on track?"
                    ),
                    recommendedDepth: .storyThree
                ),
            ]

        case .decision:
            return [
                PresetQuestionTemplate(
                    id: "decision_0",
                    topic: .decision,
                    tag: LocalizedText(zhCN: "方案 A 还是 B", zhTW: "方案 A 還是 B", en: "Option A or B"),
                    question: LocalizedText(
                        zhCN: "方案 A 和方案 B，选哪个更适合我？",
                        zhTW: "方案 A 和方案 B，選哪個比較適合我？",
                        en: "Option A or Option B, which suits me better?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "decision_1",
                    topic: .decision,
                    tag: LocalizedText(zhCN: "出手还是等", zhTW: "出手還是等", en: "Act or wait"),
                    question: LocalizedText(
                        zhCN: "现在该果断出手，还是暂缓等待时机？",
                        zhTW: "現在該果斷出手，還是暫緩等待時機？",
                        en: "Should I act decisively now, or wait for better timing?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "decision_2",
                    topic: .decision,
                    tag: LocalizedText(zhCN: "坚持还是放手", zhTW: "堅持還是放手", en: "Keep going or let go"),
                    question: LocalizedText(
                        zhCN: "这件事，我是继续坚持，还是及时收手？",
                        zhTW: "這件事，我是繼續堅持，還是及時收手？",
                        en: "Should I keep pushing on this, or cut my losses and let go?"
                    ),
                    recommendedDepth: .deepFive
                ),
                PresetQuestionTemplate(
                    id: "decision_3",
                    topic: .decision,
                    tag: LocalizedText(zhCN: "现在改好吗", zhTW: "現在改好嗎", en: "Change now?"),
                    question: LocalizedText(
                        zhCN: "现在就做出改变，会比维持现状更好吗？",
                        zhTW: "現在就做出改變，會比維持現狀更好嗎？",
                        en: "Will making the change now turn out better than staying put?"
                    ),
                    recommendedDepth: .quickOne
                ),
            ]

        case .growth:
            return [
                PresetQuestionTemplate(
                    id: "growth_0",
                    topic: .growth,
                    tag: LocalizedText(zhCN: "总是焦虑", zhTW: "總是焦慮", en: "Always anxious"),
                    question: LocalizedText(
                        zhCN: "最近总是焦虑、累，怎样才能静下来？",
                        zhTW: "最近老是焦慮、累，怎樣才能靜下來？",
                        en: "I've been anxious and drained lately. How can I settle down?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "growth_1",
                    topic: .growth,
                    tag: LocalizedText(zhCN: "卡住的原因", zhTW: "卡住的原因", en: "What it's teaching me"),
                    question: LocalizedText(
                        zhCN: "我现在卡住的这件事，想让我看清什么？",
                        zhTW: "我現在卡住的這件事，想讓我看清什麼？",
                        en: "What is this struggle trying to help me see?"
                    ),
                    recommendedDepth: .storyThree
                ),
                PresetQuestionTemplate(
                    id: "growth_2",
                    topic: .growth,
                    tag: LocalizedText(zhCN: "我的优势", zhTW: "我的優勢", en: "My strengths"),
                    question: LocalizedText(
                        zhCN: "我身上有哪些优势，能帮我走出这个局面？",
                        zhTW: "我身上有哪些優勢，能幫我走出這個局面？",
                        en: "What strengths do I have that could help me get out of this?"
                    ),
                    recommendedDepth: .quickOne
                ),
                PresetQuestionTemplate(
                    id: "growth_3",
                    topic: .growth,
                    tag: LocalizedText(zhCN: "想法和行动", zhTW: "想法和行動", en: "Thinking vs. doing"),
                    question: LocalizedText(
                        zhCN: "想法、行动和真正想要的，怎么对上？",
                        zhTW: "想法、行動和真正想要的，怎麼對上？",
                        en: "How do I line up what I think, what I do, and what I truly want?"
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
            priorityIds = [.yesNo, .threeTime, .daily, .fiveGeneral, .twoPaths, .threeMindBodySpirit, .loveVenus, .celticCross]
        case .love:
            priorityIds = [.loveVenus, .threeTime, .yesNo, .twoPaths, .threeMindBodySpirit, .daily, .fiveGeneral, .celticCross]
        case .career:
            priorityIds = [.threeTime, .twoPaths, .yesNo, .fiveGeneral, .celticCross, .threeMindBodySpirit, .daily, .loveVenus]
        case .wealth:
            priorityIds = [.yesNo, .threeTime, .twoPaths, .fiveGeneral, .celticCross, .daily, .threeMindBodySpirit, .loveVenus]
        case .decision:
            priorityIds = [.twoPaths, .yesNo, .threeTime, .fiveGeneral, .celticCross, .threeMindBodySpirit, .loveVenus, .daily]
        case .growth:
            priorityIds = [.threeMindBodySpirit, .daily, .threeTime, .fiveGeneral, .twoPaths, .yesNo, .celticCross, .loveVenus]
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

        // A real two-choice question has named options (or is a decision-topic question, which always compares two options).
        // A bare "还是" inside an ordinary sentence does not count.
        let choicePair: (choiceA: LocalizedText, choiceB: LocalizedText)? = hasTwoChoiceSignal
            ? resolveChoicePair(question: trimmed, topic: topic)
            : nil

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
        if choicePair != nil || hasPartnerSignal {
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
                zhCN: "1张速答：直接给结论",
                zhTW: "1張速答：直接給結論",
                en: "One card: quick answer"
            )
            matchReason = hasPolarSignal
                ? LocalizedText(
                    zhCN: "这是个是非题，抽 1 张牌最直接，能告诉你能不能成、关键卡在哪。",
                    zhTW: "這是個是非題，抽 1 張牌最直接，能告訴你能不能成、關鍵卡在哪。",
                    en: "A yes-or-no question. One card gives the clearest answer and the key condition."
                )
                : LocalizedText(
                    zhCN: "抽 1 张牌，直接看结论和最该做的一步。",
                    zhTW: "抽 1 張牌，直接看結論和最該做的一步。",
                    en: "One card for a straight answer and your best next step."
                )

        case .storyThree:
            if topic == .growth {
                spread = TarotSpreadsRegistry.threeMindBodySpiritSpread
                plainModeTitle = LocalizedText(
                    zhCN: "3张解内耗：纠结的事、要做的事、真正想要的",
                    zhTW: "3張解內耗：糾結的事、要做的事、真正想要的",
                    en: "Three cards: what's on your mind, what to do, what you want"
                )
                matchReason = LocalizedText(
                    zhCN: "分三步看：脑子里放不下的、现实里该做的、心里真正要的。",
                    zhTW: "分三步看：腦子裡放不下的、現實裡該做的、心裡真正要的。",
                    en: "Three steps: what's stuck in your head, what to do in real life, and what you truly want."
                )
            } else {
                spread = TarotSpreadsRegistry.threeTimeSpread
                plainModeTitle = LocalizedText(
                    zhCN: "3张看全局：起因、眼下、结果",
                    zhTW: "3張看全局：起因、眼下、結果",
                    en: "Three cards: cause, now, outcome"
                )
                matchReason = LocalizedText(
                    zhCN: "依次翻三张：先看怎么走到这一步，再看现在抓哪件事，最后看结果会怎样。",
                    zhTW: "依次翻三張：先看怎麼走到這一步，再看現在抓哪件事，最後看結果會怎樣。",
                    en: "Three cards in order: how it got here, what matters now, and where it lands."
                )
            }

        case .deepFive:
            if let choices = choicePair {
                spread = TarotSpreadsRegistry.twoPathsSpread
                let isGenericAB = isLiteralOptionABPair(choices.choiceA, choices.choiceB)
                if isGenericAB {
                    plainModeTitle = LocalizedText(
                        zhCN: "5张比两条路：方案 A 和方案 B",
                        zhTW: "5張比兩條路：方案 A 和方案 B",
                        en: "Five cards comparing Option A and Option B"
                    )
                    matchReason = LocalizedText(
                        zhCN: "先看你的底线，再分别看选方案 A 和选方案 B 时，过程顺不顺、结局怎样。",
                        zhTW: "先看你的底線，再分別看選方案 A 和選方案 B 時，過程順不順、結局怎樣。",
                        en: "Start with your core need, then compare how the process and outcome look for Option A and Option B."
                    )
                } else {
                    let shortA = compactChoiceBadge(choices.choiceA)
                    let shortB = compactChoiceBadge(choices.choiceB)
                    plainModeTitle = LocalizedText(
                        zhCN: "5张比两条路：\(shortA.zhCN)和\(shortB.zhCN)",
                        zhTW: "5張比兩條路：\(shortA.zhTW)和\(shortB.zhTW)",
                        en: "Five cards: \(shortA.en) vs. \(shortB.en)"
                    )
                    matchReason = LocalizedText(
                        zhCN: "先看你的底线，再分别看选\(choices.choiceA.zhCN)和选\(choices.choiceB.zhCN)时，过程顺不顺、结局怎样。",
                        zhTW: "先看你的底線，再分別看選\(choices.choiceA.zhTW)和選\(choices.choiceB.zhTW)時，過程順不順、結局怎樣。",
                        en: "Start with your core need, then compare how the process and outcome look for \(choices.choiceA.en) and \(choices.choiceB.en)."
                    )
                }
            } else if topic == .love {
                spread = TarotSpreadsRegistry.loveVenusSpread
                plainModeTitle = LocalizedText(
                    zhCN: "5张看关系：你的状态、TA 的想法、卡点和走向",
                    zhTW: "5張看關係：你的狀態、TA 的想法、卡點和走向",
                    en: "Five cards on the relationship: you, them, the block, the outlook"
                )
                matchReason = LocalizedText(
                    zhCN: "5 张牌分别看你的状态、TA 的真实想法、你们之间的氛围、卡点和后续走向。",
                    zhTW: "5 張牌分別看你的狀態、TA 的真實想法、你們之間的氛圍、卡點和後續走向。",
                    en: "Five cards cover your side, their side, the connection now, the main block, and where it goes."
                )
            } else {
                // Not a real choice and not about a relationship: a general five-card overview, no invented options.
                spread = TarotSpreadsRegistry.spread(for: .fiveGeneral)
                plainModeTitle = LocalizedText(
                    zhCN: "5张综合看：现状、卡点、能借的力、建议、走向",
                    zhTW: "5張綜合看：現狀、卡點、能借的力、建議、走向",
                    en: "Five-card overview: state, block, help, advice, direction"
                )
                matchReason = LocalizedText(
                    zhCN: "从现在的情况看起，找出卡点和能借的力，最后给出具体怎么做和大概的走向。",
                    zhTW: "從現在的情況看起，找出卡點和能借的力，最後給出具體怎麼做和大概的走向。",
                    en: "Starts from where things stand, finds the block and what can help, then gives a concrete step and a likely direction."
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
            isTwoChoiceQuestion: choicePair != nil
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

        guard !pairs.isEmpty else {
            return QuestionReadingAnswer(
                displayQuestion: displayQuestion,
                conclusionBadge: LocalizedText(zhCN: "等待抽牌", zhTW: "等待抽牌", en: "Waiting for cards"),
                tone: .conditional,
                confidencePercent: 70,
                directAnswer: LocalizedText(
                    zhCN: "还没有抽牌，抽完后这里会给出结论。",
                    zhTW: "還沒有抽牌，抽完後這裡會給出結論。",
                    en: "No cards drawn yet. A conclusion will appear here once you draw."
                ),
                plainBreakdown: LocalizedText(
                    zhCN: "抽完牌后，这里会逐张说明每张牌的含义。",
                    zhTW: "抽完牌後，這裡會逐張說明每張牌的含義。",
                    en: "After you draw, each card's meaning will be explained here."
                ),
                actionSteps: [LocalizedText(
                    zhCN: "抽完牌后，这里会给出具体可以做的事。",
                    zhTW: "抽完牌後，這裡會給出具體可以做的事。",
                    en: "After you draw, concrete steps will appear here."
                )],
                watchOut: LocalizedText(
                    zhCN: "抽完牌后，这里会提醒要留意的地方。",
                    zhTW: "抽完牌後，這裡會提醒要留意的地方。",
                    en: "After you draw, the things to watch out for will appear here."
                ),
                timingHint: LocalizedText(
                    zhCN: "抽完牌后，这里会给出节奏上的建议。",
                    zhTW: "抽完牌後，這裡會給出節奏上的建議。",
                    en: "After you draw, timing advice will appear here."
                )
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
        let actionSteps = buildActionSteps(spread: spread, pairs: pairs)

        // Two-Path decision synthesis anchored to the user's real options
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

        // General five-card overview: position-by-position reading, no options
        let intent = detectIntent(trimmed)
        if spread.id == .fiveGeneral && pairs.count >= 5 {
            let base = buildFiveGeneralQuestionAnswer(
                displayQuestion: displayQuestion,
                spread: spread,
                topic: topic,
                pairs: pairs,
                energyScore: energyScore,
                slotInsights: slotInsights,
                actionSteps: actionSteps,
                watchOut: watchOut,
                timingHint: timingHint
            )
            return applyIntent(intent, to: base, question: trimmed, spread: spread, topic: topic, pairs: pairs)
        }

        let (tone, badge, confidence) = evaluateOverallConclusion(
            pairs: pairs,
            energyScore: energyScore,
            yesNoVerdict: yesNoVerdict
        )

        let directAnswer = composeDirectAnswer(
            tone: tone,
            topic: topic,
            pairs: pairs,
            yesNoVerdict: yesNoVerdict
        )

        let plainBreakdown = composePlainBreakdown(
            spread: spread,
            topic: topic,
            pairs: pairs
        )

        let base = QuestionReadingAnswer(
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
        return applyIntent(intent, to: base, question: trimmed, spread: spread, topic: topic, pairs: pairs)
    }

    // MARK: - Question intent

    /// What the question is actually asking, so the answer leads with the right thing:
    /// "怎么办" gets something to do, "为什么" gets the cause, "TA 怎么想" gets the other person's card,
    /// and only real yes/no questions get a "顺不顺" verdict.
    enum QuestionIntent: Equatable {
        case howTo
        case why
        case feelings
        case yesNo
        case open
    }

    static func detectIntent(_ question: String) -> QuestionIntent {
        let q = question.lowercased()
        func has(_ tokens: [String]) -> Bool { tokens.contains { q.contains($0) } }
        if has(["怎么办", "怎麼辦", "怎么做", "怎麼做", "该怎么", "該怎麼", "要怎么", "要怎麼", "如何", "怎样才", "怎樣才",
                "怎么处理", "怎麼處理", "怎么面对", "怎麼面對", "怎么挽回", "怎麼挽回", "该做什么", "該做什麼", "怎么哄", "怎麼哄",
                "what should i do", "how do i", "how can i", "how should i"]) {
            return .howTo
        }
        if has(["为什么", "為什麼", "为何", "為何", "why "]) || q.hasPrefix("why") {
            return .why
        }
        if has(["怎么看我", "怎麼看我", "怎么想", "怎麼想", "在想什么", "在想什麼", "喜欢我", "喜歡我", "爱我", "愛我",
                "真心", "对我有", "對我有", "how do they feel", "feel about me", "like me"]) {
            return .feelings
        }
        if has(["会不会", "會不會", "能不能", "可不可以", "是否", "会顺利", "會順利", "吗", "嗎", "will ", "can i", "should i"]) {
            return .yesNo
        }
        return .open
    }

    /// Position of the card that best answers each intent in each spread.
    private static func actionIndex(spread: TarotSpread, count: Int) -> Int {
        switch spread.id {
        case .fiveGeneral, .loveVenus: return min(3, count - 1)
        case .threeTime, .threeMindBodySpirit: return min(1, count - 1)
        default: return count == 1 ? 0 : count / 2
        }
    }

    private static func causeIndex(spread: TarotSpread, count: Int) -> Int {
        switch spread.id {
        case .fiveGeneral: return min(1, count - 1)
        case .loveVenus: return min(3, count - 1)
        default: return 0
        }
    }

    private static func isConflictSituation(_ question: String) -> Bool {
        ["吵架", "吵了", "冷战", "冷戰", "生气", "生氣", "闹别扭", "鬧彆扭", "在哭", "哭了", "fight", "argu", "crying"]
            .contains { question.lowercased().contains($0) }
    }

    private static func applyIntent(
        _ intent: QuestionIntent,
        to base: QuestionReadingAnswer,
        question: String,
        spread: TarotSpread,
        topic: ReadingTopic,
        pairs: [(DrawnCard, TarotCard)]
    ) -> QuestionReadingAnswer {
        guard !pairs.isEmpty else { return base }
        let badge: LocalizedText
        let direct: LocalizedText

        switch intent {
        case .yesNo, .open:
            return base

        case .howTo:
            let action = pairs[actionIndex(spread: spread, count: pairs.count)]
            let advice = action.1.meaning(for: action.0.orientation).advice
            let conflict = isConflictSituation(question)
            let hint = conflict
                ? LocalizedText(
                    zhCN: "眼下先顾对方的情绪：先过去陪着，听对方把话说完，讲道理可以晚一点。",
                    zhTW: "眼下先顧對方的情緒：先過去陪著，聽對方把話說完，講道理可以晚一點。",
                    en: "First tend to their feelings: go to them, listen until they're done, and save the reasoning for later. "
                )
                : LocalizedText(zhCN: "", zhTW: "", en: "")
            // A second card adds context: the other person's card in a love spread, otherwise what's in the way.
            let contextLine: LocalizedText
            if spread.id == .loveVenus, pairs.count > 1 {
                let partner = pairs[1]
                contextLine = LocalizedText(
                    zhCN: "对方那边是\(cardTag(partner).zhCN)：\(terminated(partner.1.meaning(for: partner.0.orientation).love.zhCN, english: false))",
                    zhTW: "對方那邊是\(cardTag(partner).zhTW)：\(terminated(partner.1.meaning(for: partner.0.orientation).love.zhTW, english: false))",
                    en: "Their side is \(cardTag(partner).en): \(terminated(partner.1.meaning(for: partner.0.orientation).love.en, english: true))"
                )
            } else {
                let cause = pairs[causeIndex(spread: spread, count: pairs.count)]
                contextLine = cause.0.positionIndex == action.0.positionIndex
                    ? LocalizedText(zhCN: "", zhTW: "", en: "")
                    : LocalizedText(
                        zhCN: "要先处理的是\(cardTag(cause).zhCN)：\(terminated(focusText(of: cause, topic: topic).zhCN, english: false))",
                        zhTW: "要先處理的是\(cardTag(cause).zhTW)：\(terminated(focusText(of: cause, topic: topic).zhTW, english: false))",
                        en: "What needs handling first is \(cardTag(cause).en): \(terminated(focusText(of: cause, topic: topic).en, english: true))"
                    )
            }
            direct = LocalizedText(
                zhCN: "\(hint.zhCN)牌给的建议是\(cardTag(action).zhCN)：\(terminated(advice.zhCN, english: false))\(contextLine.zhCN)",
                zhTW: "\(hint.zhTW)牌給的建議是\(cardTag(action).zhTW)：\(terminated(advice.zhTW, english: false))\(contextLine.zhTW)",
                en: "\(hint.en)The advice card is \(cardTag(action).en): \(terminated(advice.en, english: true)) \(contextLine.en)"
            )
            if conflict {
                badge = LocalizedText(zhCN: "先去安抚对方", zhTW: "先去安撫對方", en: "Comfort them first")
            } else if isRiskCard(action) {
                badge = LocalizedText(zhCN: "先缓一缓，别硬来", zhTW: "先緩一緩，別硬來", en: "Slow down first")
            } else if base.tone == .favorable {
                badge = LocalizedText(zhCN: "可以主动去做", zhTW: "可以主動去做", en: "Go ahead and act")
            } else {
                badge = LocalizedText(zhCN: "先沟通，再行动", zhTW: "先溝通，再行動", en: "Talk first, then act")
            }

        case .why:
            let cause = pairs[causeIndex(spread: spread, count: pairs.count)]
            let meaning = cause.1.meaning(for: cause.0.orientation)
            direct = LocalizedText(
                zhCN: "主要原因在\(cardTag(cause).zhCN)：\(terminated(focusText(of: cause, topic: topic).zhCN, english: false))可以这样改：\(terminated(meaning.advice.zhCN, english: false))",
                zhTW: "主要原因在\(cardTag(cause).zhTW)：\(terminated(focusText(of: cause, topic: topic).zhTW, english: false))可以這樣改：\(terminated(meaning.advice.zhTW, english: false))",
                en: "The main reason is \(cardTag(cause).en): \(terminated(focusText(of: cause, topic: topic).en, english: true)) What helps: \(terminated(meaning.advice.en, english: true))"
            )
            badge = isRiskCard(cause)
                ? LocalizedText(zhCN: "找到卡点了，能改", zhTW: "找到卡點了，能改", en: "Found the snag")
                : LocalizedText(zhCN: "问题不大，能改", zhTW: "問題不大，能改", en: "Not a big problem")

        case .feelings:
            guard topic == .love || spread.id == .loveVenus else { return base }
            let target = spread.id == .loveVenus && pairs.count > 1 ? pairs[1] : pairs[0]
            let score = cardFavorableScore(drawn: target.0, card: target.1)
            direct = LocalizedText(
                zhCN: "代表对方的是\(cardTag(target).zhCN)：\(terminated(target.1.meaning(for: target.0.orientation).love.zhCN, english: false))",
                zhTW: "代表對方的是\(cardTag(target).zhTW)：\(terminated(target.1.meaning(for: target.0.orientation).love.zhTW, english: false))",
                en: "The card for them is \(cardTag(target).en): \(terminated(target.1.meaning(for: target.0.orientation).love.en, english: true))"
            )
            if isRiskCard(target) {
                badge = LocalizedText(zhCN: "对方现在有顾虑", zhTW: "對方現在有顧慮", en: "They have doubts now")
            } else if score >= 78 {
                badge = LocalizedText(zhCN: "对方对你有好感", zhTW: "對方對你有好感", en: "They like you")
            } else {
                badge = LocalizedText(zhCN: "对方心情比较复杂", zhTW: "對方心情比較複雜", en: "Mixed feelings")
            }
        }

        return QuestionReadingAnswer(
            displayQuestion: base.displayQuestion,
            conclusionBadge: badge,
            tone: base.tone,
            confidencePercent: base.confidencePercent,
            directAnswer: direct,
            plainBreakdown: base.plainBreakdown,
            actionSteps: base.actionSteps,
            watchOut: base.watchOut,
            timingHint: base.timingHint,
            twoPathComparison: base.twoPathComparison,
            slotInsights: base.slotInsights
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
                zhCN: "最近最该注意的事",
                zhTW: "最近最該注意的事",
                en: "What matters most lately"
            )
        case .love:
            return LocalizedText(
                zhCN: "这段关系现在是什么状况，会往哪走",
                zhTW: "這段關係現在是什麼狀況，會往哪走",
                en: "Where this relationship stands and where it's going"
            )
        case .career:
            return LocalizedText(
                zhCN: "工作或学业眼下的关键和结果",
                zhTW: "工作或學業眼下的關鍵和結果",
                en: "The key point in work or study and where it leads"
            )
        case .wealth:
            return LocalizedText(
                zhCN: "最近的钱上机会和风险",
                zhTW: "最近的錢上機會和風險",
                en: "Money opportunities and risks lately"
            )
        case .decision:
            return LocalizedText(
                zhCN: "两条路怎么比，选哪边更合适",
                zhTW: "兩條路怎麼比，選哪邊比較合適",
                en: "Comparing two paths and which fits better"
            )
        case .growth:
            return LocalizedText(
                zhCN: "内耗怎么解开，下一步做什么",
                zhTW: "內耗怎麼解開，下一步做什麼",
                en: "Clearing the mental noise and the next step"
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
        pairs: [(DrawnCard, TarotCard)],
        energyScore: Int,
        yesNoVerdict: YesNoVerdict?
    ) -> (QuestionAnswerTone, LocalizedText, Int) {
        if let verdict = yesNoVerdict {
            switch verdict.answer {
            case .yes:
                return (
                    .favorable,
                    LocalizedText(zhCN: "偏顺利", zhTW: "偏順利", en: "Looks favorable"),
                    verdict.confidence
                )
            case .neutral:
                return (
                    .conditional,
                    LocalizedText(
                        zhCN: "有机会，先补上一个条件",
                        zhTW: "有機會，先補上一個條件",
                        en: "Possible, fix one thing first"
                    ),
                    verdict.confidence
                )
            case .no:
                return (
                    .cautious,
                    LocalizedText(zhCN: "建议先等等", zhTW: "建議先等等", en: "Better to wait"),
                    verdict.confidence
                )
            }
        }

        // Weight the outcome card slightly higher than earlier background cards
        var weightedTotal = 0
        var weightSum = 0
        for (idx, pair) in pairs.enumerated() {
            let weight = (idx == pairs.count - 1) ? 3 : 2
            weightedTotal += cardFavorableScore(drawn: pair.0, card: pair.1) * weight
            weightSum += weight
        }
        let avg = weightSum > 0 ? (weightedTotal / weightSum) : energyScore
        var blended = min(95, max(54, (avg + energyScore) / 2))

        // The outcome card has the last word: a hard outcome can't read as "favorable",
        // and a clearly good outcome can't read as "resistance".
        if let outcome = pairs.last {
            let outcomeScore = cardFavorableScore(drawn: outcome.0, card: outcome.1)
            if outcomeScore < 70 { blended = min(blended, 77) }
            if outcomeScore >= 82 { blended = max(blended, 66) }
        }

        if blended >= 78 {
            return (
                .favorable,
                LocalizedText(zhCN: "偏顺利", zhTW: "偏順利", en: "Looks favorable"),
                blended
            )
        } else if blended >= 66 {
            return (
                .conditional,
                LocalizedText(
                    zhCN: "有机会，看你怎么做",
                    zhTW: "有機會，看你怎麼做",
                    en: "Possible, depends on your move"
                ),
                blended
            )
        } else {
            return (
                .cautious,
                LocalizedText(zhCN: "有阻力", zhTW: "有阻力", en: "Some resistance"),
                blended
            )
        }
    }

    /// One plain sentence describing the overall direction, shared by all spreads.
    private static func leadSentence(for tone: QuestionAnswerTone) -> LocalizedText {
        switch tone {
        case .favorable:
            return LocalizedText(
                zhCN: "整体偏顺，这件事有机会往下推进。",
                zhTW: "整體偏順，這件事有機會往下推進。",
                en: "Overall this looks favorable, and it can keep moving forward."
            )
        case .conditional:
            return LocalizedText(
                zhCN: "还说不准，要看你接下来怎么做。",
                zhTW: "還說不準，要看你接下來怎麼做。",
                en: "Nothing is settled yet. The key step you take next will shape the result."
            )
        case .cautious, .optionA, .optionB, .balancedPaths:
            return LocalizedText(
                zhCN: "眼下阻力不小，先别硬推，先把卡住的地方解决。",
                zhTW: "眼下阻力不小，先別硬推，先把卡住的地方解決。",
                en: "There is real resistance right now, so clear the block before pushing."
            )
        }
    }

    /// "Name (Upright)" style tag for one drawn card.
    private static func cardTag(_ pair: (DrawnCard, TarotCard)) -> LocalizedText {
        let orient = pair.0.orientation.localizedName
        return LocalizedText(
            zhCN: "\(pair.1.name.zhCN)（\(orient.zhCN)）",
            zhTW: "\(pair.1.name.zhTW)（\(orient.zhTW)）",
            en: "\(pair.1.name.en) (\(orient.en))"
        )
    }

    /// Ends a sentence exactly once, whether or not the source text already has punctuation.
    private static func terminated(_ value: String, english: Bool) -> String {
        let punct = CharacterSet(charactersIn: "。.!！?？;；").union(.whitespacesAndNewlines)
        let core = value.trimmingCharacters(in: punct)
        guard !core.isEmpty else { return "" }
        return core + (english ? "." : "。")
    }

    /// "Label: Name (Upright). body" line for one card.
    private static func cardLine(
        label: LocalizedText,
        pair: (DrawnCard, TarotCard),
        body: LocalizedText
    ) -> LocalizedText {
        let tag = cardTag(pair)
        return LocalizedText(
            zhCN: "\(label.zhCN)：\(tag.zhCN)。\(terminated(body.zhCN, english: false))",
            zhTW: "\(label.zhTW)：\(tag.zhTW)。\(terminated(body.zhTW, english: false))",
            en: "\(label.en): \(tag.en). \(terminated(body.en, english: true))"
        )
    }

    private static func joinLines(_ lines: [LocalizedText]) -> LocalizedText {
        LocalizedText(
            zhCN: lines.map { $0.zhCN }.joined(separator: "\n"),
            zhTW: lines.map { $0.zhTW }.joined(separator: "\n"),
            en: lines.map { $0.en }.joined(separator: "\n")
        )
    }

    private static func composeDirectAnswer(
        tone: QuestionAnswerTone,
        topic: ReadingTopic,
        pairs: [(DrawnCard, TarotCard)],
        yesNoVerdict: YesNoVerdict?
    ) -> LocalizedText {
        let outcomePair = pairs[pairs.count - 1]
        let outcomeMeaning = outcomePair.1.meaning(for: outcomePair.0.orientation)
        let focus = outcomeMeaning.focusText(for: topic)

        if let verdict = yesNoVerdict, pairs.count == 1 {
            return LocalizedText(
                zhCN: "\(verdict.rationale.zhCN)原因是：\(terminated(focus.zhCN, english: false))现在最好做的是：\(terminated(outcomeMeaning.advice.zhCN, english: false))",
                zhTW: "\(verdict.rationale.zhTW)原因是：\(terminated(focus.zhTW, english: false))現在最好做的是：\(terminated(outcomeMeaning.advice.zhTW, english: false))",
                en: "\(verdict.rationale.en) Why: \(terminated(focus.en, english: true)) Best move now: \(terminated(outcomeMeaning.advice.en, english: true))"
            )
        }

        let lead = leadSentence(for: tone)
        let tag = cardTag(outcomePair)
        return LocalizedText(
            zhCN: "\(lead.zhCN)结果牌是\(tag.zhCN)，\(terminated(focus.zhCN, english: false))",
            zhTW: "\(lead.zhTW)結果牌是\(tag.zhTW)，\(terminated(focus.zhTW, english: false))",
            en: "\(lead.en) The outcome card is \(tag.en): \(terminated(focus.en, english: true))"
        )
    }

    private static func composePlainBreakdown(
        spread: TarotSpread,
        topic: ReadingTopic,
        pairs: [(DrawnCard, TarotCard)]
    ) -> LocalizedText {
        switch spread.id {
        case .daily, .yesNo:
            let pair = pairs[0]
            let meaning = pair.1.meaning(for: pair.0.orientation)
            let focus = meaning.focusText(for: topic)
            let summary = meaning.summary
            let tag = cardTag(pair)
            let kws = keywordPhrase(pair.0.orientation == .upright ? pair.1.uprightKeywords : pair.1.reversedKeywords)
            // The direct answer already quotes the topic-specific meaning; only add the general one when it differs.
            let extraCN = summary.zhCN == focus.zhCN ? "" : " \(terminated(summary.zhCN, english: false))"
            let extraTW = summary.zhTW == focus.zhTW ? "" : " \(terminated(summary.zhTW, english: false))"
            let extraEN = summary.en == focus.en ? "" : " \(terminated(summary.en, english: true))"
            return LocalizedText(
                zhCN: "抽到\(tag.zhCN)，关键词是\(kws.zhCN)。\(extraCN)",
                zhTW: "抽到\(tag.zhTW)，關鍵詞是\(kws.zhTW)。\(extraTW)",
                en: "Drew \(tag.en). Keywords: \(kws.en).\(extraEN)"
            )

        case .threeTime where pairs.count >= 3:
            let past = pairs[0], now = pairs[1], future = pairs[2]
            return joinLines([
                cardLine(
                    label: LocalizedText(zhCN: "1. 起因", zhTW: "1. 起因", en: "1. Cause"),
                    pair: past,
                    body: focusText(of: past, topic: topic)
                ),
                cardLine(
                    label: LocalizedText(zhCN: "2. 眼下关键", zhTW: "2. 眼下關鍵", en: "2. Key now"),
                    pair: now,
                    body: focusText(of: now, topic: topic)
                ),
                cardLine(
                    label: LocalizedText(zhCN: "3. 最终结果", zhTW: "3. 最終結果", en: "3. Outcome"),
                    pair: future,
                    body: focusText(of: future, topic: topic)
                ),
            ])

        case .threeMindBodySpirit where pairs.count >= 3:
            let mind = pairs[0], body = pairs[1], spirit = pairs[2]
            return joinLines([
                cardLine(
                    label: LocalizedText(zhCN: "1. 脑子里的纠结", zhTW: "1. 腦子裡的糾結", en: "1. Mental knot"),
                    pair: mind,
                    body: mind.1.meaning(for: mind.0.orientation).summary
                ),
                cardLine(
                    label: LocalizedText(zhCN: "2. 现实该做的事", zhTW: "2. 現實該做的事", en: "2. What to do"),
                    pair: body,
                    body: body.1.meaning(for: body.0.orientation).advice
                ),
                cardLine(
                    label: LocalizedText(zhCN: "3. 心里真正要的", zhTW: "3. 心裡真正要的", en: "3. What you want"),
                    pair: spirit,
                    body: spirit.1.affirmation
                ),
            ])

        case .loveVenus where pairs.count >= 5:
            let you = pairs[0], partner = pairs[1], bond = pairs[2], block = pairs[3], future = pairs[4]
            return joinLines([
                cardLine(
                    label: LocalizedText(zhCN: "• 你这边", zhTW: "• 你這邊", en: "• Your side"),
                    pair: you,
                    body: you.1.meaning(for: you.0.orientation).love
                ),
                cardLine(
                    label: LocalizedText(zhCN: "• TA 心里", zhTW: "• TA 心裡", en: "• Their view"),
                    pair: partner,
                    body: partner.1.meaning(for: partner.0.orientation).love
                ),
                cardLine(
                    label: LocalizedText(zhCN: "• 现在的默契", zhTW: "• 現在的默契", en: "• Chemistry now"),
                    pair: bond,
                    body: bond.1.meaning(for: bond.0.orientation).summary
                ),
                cardLine(
                    label: LocalizedText(zhCN: "• 核心卡点", zhTW: "• 核心卡點", en: "• Main block"),
                    pair: block,
                    body: block.1.meaning(for: block.0.orientation).advice
                ),
                cardLine(
                    label: LocalizedText(zhCN: "• 后续走向", zhTW: "• 後續走向", en: "• Outcome"),
                    pair: future,
                    body: future.1.meaning(for: future.0.orientation).love
                ),
            ])

        default:
            // Celtic Cross (10 cards) or fallback multi-card summary
            let core = pairs[0]
            let mid = pairs[pairs.count / 2]
            let end = pairs[pairs.count - 1]
            return joinLines([
                cardLine(
                    label: LocalizedText(zhCN: "• 眼下处境", zhTW: "• 眼下處境", en: "• Right now"),
                    pair: core,
                    body: focusText(of: core, topic: topic)
                ),
                cardLine(
                    label: LocalizedText(zhCN: "• 关键转折", zhTW: "• 關鍵轉折", en: "• Turning point"),
                    pair: mid,
                    body: focusText(of: mid, topic: topic)
                ),
                cardLine(
                    label: LocalizedText(zhCN: "• 最终结局", zhTW: "• 最終結局", en: "• Final outcome"),
                    pair: end,
                    body: focusText(of: end, topic: topic)
                ),
            ])
        }
    }

    /// True when this draw clearly points at a difficulty: an upright "no" card or a reversed "yes" card.
    /// Reversed "no" cards are easing up, and neutral cards can read either way, so neither counts.
    private static func isRiskCard(_ pair: (DrawnCard, TarotCard)) -> Bool {
        switch (pair.1.yesNoPolarity, pair.0.orientation) {
        case (.no, .upright), (.yes, .reversed): return true
        default: return false
        }
    }

    /// Keywords for what could go wrong: a risk card's own keywords, otherwise its reversed side
    /// (the "too much of a good thing" risk of a friendly upright card).
    private static func riskKeywords(of pair: (DrawnCard, TarotCard)) -> LocalizedList {
        if isRiskCard(pair) {
            return pair.0.orientation == .upright ? pair.1.uprightKeywords : pair.1.reversedKeywords
        }
        return pair.0.orientation == .upright ? pair.1.reversedKeywords : pair.1.uprightKeywords
    }

    private static func keywordPhrase(_ list: LocalizedList, limit: Int = 3) -> LocalizedText {
        LocalizedText(
            zhCN: list.zhCN.prefix(limit).joined(separator: "、"),
            zhTW: list.zhTW.prefix(limit).joined(separator: "、"),
            en: list.en.prefix(limit).joined(separator: ", ")
        )
    }

    private static func focusText(of pair: (DrawnCard, TarotCard), topic: ReadingTopic) -> LocalizedText {
        pair.1.meaning(for: pair.0.orientation).focusText(for: topic)
    }

    /// Five-card general overview: direct answer from the direction card, one line per position, action steps from the advice/blocker/helper cards.
    private static func buildFiveGeneralQuestionAnswer(
        displayQuestion: LocalizedText,
        spread: TarotSpread,
        topic: ReadingTopic,
        pairs: [(DrawnCard, TarotCard)],
        energyScore: Int,
        slotInsights: [CardSlotPlainInsight],
        actionSteps: [LocalizedText],
        watchOut: LocalizedText,
        timingHint: LocalizedText
    ) -> QuestionReadingAnswer {
        let (tone, badge, confidence) = evaluateOverallConclusion(
            pairs: pairs,
            energyScore: energyScore,
            yesNoVerdict: nil
        )

        let pathPair = pairs[4]
        let lead = leadSentence(for: tone)
        let directAnswer = LocalizedText(
            zhCN: "\(lead.zhCN)从走向牌看，\(cardTag(pathPair).zhCN)：\(terminated(focusText(of: pathPair, topic: topic).zhCN, english: false))",
            zhTW: "\(lead.zhTW)從走向牌看，\(cardTag(pathPair).zhTW)：\(terminated(focusText(of: pathPair, topic: topic).zhTW, english: false))",
            en: "\(lead.en) Looking at the direction card, \(cardTag(pathPair).en): \(terminated(focusText(of: pathPair, topic: topic).en, english: true))"
        )

        let lines: [LocalizedText] = pairs.enumerated().map { idx, pair in
            let label = spread.positions.indices.contains(idx)
                ? spread.positions[idx].title
                : LocalizedText(zhCN: "第\(idx + 1)张", zhTW: "第\(idx + 1)張", en: "Card \(idx + 1)")
            let meaning = pair.1.meaning(for: pair.0.orientation)
            let score = cardFavorableScore(drawn: pair.0, card: pair.1)
            let body: LocalizedText
            switch idx {
            case 1 where score >= 78:
                // A friendly card in the "what's in the way" slot: the block is small; name the risk instead.
                let risk = keywordPhrase(riskKeywords(of: pair))
                body = LocalizedText(
                    zhCN: "这里抽到的是好牌，阻力不大。要防的是\(risk.zhCN)。",
                    zhTW: "這裡抽到的是好牌，阻力不大。要防的是\(risk.zhTW)。",
                    en: "A friendly card here, so the block is small. Watch for \(risk.en)."
                )
            case 1:
                body = meaning.summary
            case 2 where score < 66:
                body = LocalizedText(
                    zhCN: "外部能借的力不多，主要靠你自己。\(meaning.advice.zhCN)",
                    zhTW: "外部能借的力不多，主要靠你自己。\(meaning.advice.zhTW)",
                    en: "Not much outside help here; this one is mostly on you. \(meaning.advice.en)"
                )
            case 3:
                body = meaning.advice
            default:
                body = focusText(of: pair, topic: topic)
            }
            return cardLine(label: label, pair: pair, body: body)
        }

        return QuestionReadingAnswer(
            displayQuestion: displayQuestion,
            conclusionBadge: badge,
            tone: tone,
            confidencePercent: confidence,
            directAnswer: directAnswer,
            plainBreakdown: joinLines(lines),
            actionSteps: actionSteps,
            watchOut: watchOut,
            timingHint: timingHint,
            twoPathComparison: nil,
            slotInsights: slotInsights
        )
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

        let optA = promptPlan.choiceALabel ?? genericChoicePair.choiceA
        let optB = promptPlan.choiceBLabel ?? genericChoicePair.choiceB
        let shortA = compactChoiceBadge(optA)
        let shortB = compactChoiceBadge(optB)

        let scoreA = (cardFavorableScore(drawn: aProc.0, card: aProc.1) + cardFavorableScore(drawn: aOut.0, card: aOut.1) * 2) / 3
        let scoreB = (cardFavorableScore(drawn: bProc.0, card: bProc.1) + cardFavorableScore(drawn: bOut.0, card: bOut.1) * 2) / 3
        let delta = scoreA - scoreB

        let aOutFocus = focusText(of: aOut, topic: topic)
        let bOutFocus = focusText(of: bOut, topic: topic)

        let tone: QuestionAnswerTone
        let badge: LocalizedText
        let heroDirect: LocalizedText
        let rec: LocalizedText

        if delta >= 5 {
            tone = .optionA
            badge = LocalizedText(
                zhCN: "倾向选\(shortA.zhCN)",
                zhTW: "傾向選\(shortA.zhTW)",
                en: "Leans toward \(shortA.en)"
            )
            heroDirect = LocalizedText(
                zhCN: "牌面偏向\(optA.zhCN)。走这条路，\(terminated(aOutFocus.zhCN, english: false))",
                zhTW: "牌面偏向\(optA.zhTW)。走這條路，\(terminated(aOutFocus.zhTW, english: false))",
                en: "The cards lean toward \(optA.en). Walking this path: \(terminated(aOutFocus.en, english: true))"
            )
            rec = LocalizedText(
                zhCN: "\(optA.zhCN)的顺畅度 \(scoreA)%，\(optB.zhCN)是 \(scoreB)%。结局落在\(aOut.1.name.zhCN)，阻力小，落地更顺。",
                zhTW: "\(optA.zhTW)的順暢度 \(scoreA)%，\(optB.zhTW)是 \(scoreB)%。結局落在\(aOut.1.name.zhTW)，阻力小，落地更順。",
                en: "\(optA.en) scores \(scoreA)% against \(scoreB)% for \(optB.en), ending on \(aOut.1.name.en) with less friction."
            )
        } else if delta <= -5 {
            tone = .optionB
            badge = LocalizedText(
                zhCN: "倾向选\(shortB.zhCN)",
                zhTW: "傾向選\(shortB.zhTW)",
                en: "Leans toward \(shortB.en)"
            )
            heroDirect = LocalizedText(
                zhCN: "牌面偏向\(optB.zhCN)。和\(optA.zhCN)比，走\(optB.zhCN)的长远结果更稳：\(terminated(bOutFocus.zhCN, english: false))",
                zhTW: "牌面偏向\(optB.zhTW)。和\(optA.zhTW)比，走\(optB.zhTW)的長遠結果更穩：\(terminated(bOutFocus.zhTW, english: false))",
                en: "The cards lean toward \(optB.en). Compared with \(optA.en), its long-term result looks steadier: \(terminated(bOutFocus.en, english: true))"
            )
            rec = LocalizedText(
                zhCN: "\(optB.zhCN)的顺畅度 \(scoreB)%，\(optA.zhCN)是 \(scoreA)%。结局落在\(bOut.1.name.zhCN)，隐患少，后面更稳。",
                zhTW: "\(optB.zhTW)的順暢度 \(scoreB)%，\(optA.zhTW)是 \(scoreA)%。結局落在\(bOut.1.name.zhTW)，隱患少，後面更穩。",
                en: "\(optB.en) scores \(scoreB)% against \(scoreA)% for \(optA.en), ending on \(bOut.1.name.en) with fewer hidden risks."
            )
        } else {
            tone = .balancedPaths
            badge = LocalizedText(
                zhCN: "两条路差不多",
                zhTW: "兩條路差不多",
                en: "Both paths are close"
            )
            heroDirect = LocalizedText(
                zhCN: "两条路差得不多。想主动打开新局面，就选\(optA.zhCN)；想稳妥、把节奏握在手里，就选\(optB.zhCN)。",
                zhTW: "兩條路差得不多。想主動打開新局面，就選\(optA.zhTW)；想穩妥、把節奏握在手裡，就選\(optB.zhTW)。",
                en: "The two paths are close. Pick \(optA.en) for fresh momentum, or \(optB.en) for steadier control."
            )
            let aKw = aOut.1.uprightKeywords.zhCN.first ?? "突破"
            let bKw = bOut.1.uprightKeywords.zhCN.first ?? "稳健"
            let aKwEN = aOut.1.uprightKeywords.en.first ?? "momentum"
            let bKwEN = bOut.1.uprightKeywords.en.first ?? "stability"
            rec = LocalizedText(
                zhCN: "\(optA.zhCN)（\(scoreA)%）偏主动，牌面重在\(aKw)；\(optB.zhCN)（\(scoreB)%）偏稳，牌面重在\(bKw)。按你最在意的那点定。",
                zhTW: "\(optA.zhTW)（\(scoreA)%）偏主動，牌面重在\(aKw)；\(optB.zhTW)（\(scoreB)%）偏穩，牌面重在\(bKw)。按你最在意的那點定。",
                en: "\(optA.en) (\(scoreA)%) favors \(aKwEN); \(optB.en) (\(scoreB)%) favors \(bKwEN). Pick by what matters most to you."
            )
        }

        let summaryA = joinLines([
            cardLine(
                label: LocalizedText(zhCN: "走起来", zhTW: "走起來", en: "Day to day"),
                pair: aProc,
                body: aProc.1.meaning(for: aProc.0.orientation).summary
            ),
            cardLine(
                label: LocalizedText(zhCN: "结局", zhTW: "結局", en: "Outcome"),
                pair: aOut,
                body: aOutFocus
            ),
        ])

        let summaryB = joinLines([
            cardLine(
                label: LocalizedText(zhCN: "走起来", zhTW: "走起來", en: "Day to day"),
                pair: bProc,
                body: bProc.1.meaning(for: bProc.0.orientation).summary
            ),
            cardLine(
                label: LocalizedText(zhCN: "结局", zhTW: "結局", en: "Outcome"),
                pair: bOut,
                body: bOutFocus
            ),
        ])

        let comparison = TwoPathComparisonSummary(
            pathATitle: optA,
            pathAScore: scoreA,
            pathASummary: summaryA,
            pathBTitle: optB,
            pathBScore: scoreB,
            pathBSummary: summaryB,
            recommendation: rec
        )

        let stanceMeaning = stance.1.meaning(for: stance.0.orientation)
        let stanceNote = LocalizedText(
            zhCN: "你最不能委屈的是\(cardTag(stance).zhCN)。\(terminated(stanceMeaning.summary.zhCN, english: false))不管选哪边，都先守住：\(terminated(stanceMeaning.advice.zhCN, english: false))",
            zhTW: "你最不能委屈的是\(cardTag(stance).zhTW)。\(terminated(stanceMeaning.summary.zhTW, english: false))不管選哪邊，都先守住：\(terminated(stanceMeaning.advice.zhTW, english: false))",
            en: "Your core need is \(cardTag(stance).en). \(terminated(stanceMeaning.summary.en, english: true)) Whichever you choose, hold onto this: \(terminated(stanceMeaning.advice.en, english: true))"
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
        spread: TarotSpread,
        pairs: [(DrawnCard, TarotCard)]
    ) -> [LocalizedText] {
        var steps: [LocalizedText] = []
        var seenCN: Set<String> = []

        let candidateIndices: [Int]
        if spread.id == .fiveGeneral && pairs.count >= 5 {
            // advice card, blocker, helper
            candidateIndices = [3, 1, 2]
        } else if pairs.count <= 3 {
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
        let watchLabel = LocalizedText(zhCN: "要留意", zhTW: "要留意", en: "Watch out")

        if spread.id == .loveVenus, pairs.count > 3 {
            let pair = pairs[3]
            return cardLine(label: watchLabel, pair: pair, body: pair.1.meaning(for: pair.0.orientation).love)
        }
        // Name the risk with the weakest card's keywords so this line adds something the breakdown didn't say.
        if let weakest = pairs.filter({ isRiskCard($0) })
            .min(by: { cardFavorableScore(drawn: $0.0, card: $0.1) < cardFavorableScore(drawn: $1.0, card: $1.1) }) {
            let risk = keywordPhrase(riskKeywords(of: weakest))
            let tag = cardTag(weakest)
            return LocalizedText(
                zhCN: "最需要小心的是\(tag.zhCN)提到的\(risk.zhCN)。遇到这类苗头，先停下来想清楚再动。",
                zhTW: "最需要小心的是\(tag.zhTW)提到的\(risk.zhTW)。遇到這類苗頭，先停下來想清楚再動。",
                en: "The main thing to watch is what \(tag.en) points to: \(risk.en). If you see signs of it, pause and think before acting."
            )
        }
        let anchor = pairs.first(where: { $0.0.orientation == .upright }) ?? pairs[0]
        let kws = riskKeywords(of: anchor)
        return LocalizedText(
            zhCN: "要留意别陷进\(kws.zhCN.joined(separator: "、"))这类情况，按自己的节奏稳稳走就行。",
            zhTW: "要留意別陷進\(kws.zhTW.joined(separator: "、"))這類情況，按自己的節奏穩穩走就行。",
            en: "Avoid slipping into \(kws.en.joined(separator: ", ")). Steady pacing wins."
        )
    }

    private static func buildTimingHint(
        dominant: TarotElement,
        reversedCount: Int,
        total: Int
    ) -> LocalizedText {
        if Double(reversedCount) / Double(max(1, total)) > 0.5 {
            return LocalizedText(
                zhCN: "先别急，等 3 到 7 天把情况摸清，再做大决定。",
                zhTW: "先別急，等 3 到 7 天把情況摸清，再做大決定。",
                en: "Hold off 3 to 7 days so the facts settle before a big call."
            )
        }
        switch dominant {
        case .fire:
            return LocalizedText(
                zhCN: "这件事适合快一点，1 到 2 周内先迈出第一步。",
                zhTW: "這件事適合快一點，1 到 2 週內先邁出第一步。",
                en: "Act within 1 to 2 weeks while the momentum is there."
            )
        case .air:
            return LocalizedText(
                zhCN: "这周把话说清楚、把条件列出来，事情就能往前走。",
                zhTW: "這週把話說清楚、把條件列出來，事情就能往前走。",
                en: "Clear the air or list the facts this week, and things will move."
            )
        case .water:
            return LocalizedText(
                zhCN: "别急，未来两三周顺着相处把信任慢慢攒起来。",
                zhTW: "別急，未來兩三週順著相處把信任慢慢攢起來。",
                en: "Build trust gradually over the next two to four weeks."
            )
        case .earth:
            return LocalizedText(
                zhCN: "需要慢慢做，踏实执行一两个月会见到效果。",
                zhTW: "需要慢慢做，踏實執行一兩個月會見到效果。",
                en: "Steady work pays off over one to three months."
            )
        case .spirit:
            return LocalizedText(
                zhCN: "时机比较关键，近期有新机会出现就及时接住。",
                zhTW: "時機比較關鍵，近期有新機會出現就及時接住。",
                en: "This is a key window. Take the next real opening when it appears."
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
            return LocalizedText(zhCN: "这件事能不能成", zhTW: "這件事能不能成", en: "Will It Work Out")
        case "past":
            return LocalizedText(zhCN: "事情怎么走到这一步", zhTW: "事情怎麼走到這一步", en: "How It Got Here")
        case "present":
            return LocalizedText(zhCN: "眼下最关键的一步", zhTW: "眼下最關鍵的一步", en: "The Key Move Now")
        case "future":
            return LocalizedText(zhCN: "接下来的结果", zhTW: "接下來的結果", en: "Where It Lands")
        case "mind":
            return LocalizedText(zhCN: "脑子里反复纠结的事", zhTW: "腦子裡反覆糾結的事", en: "What You Keep Overthinking")
        case "body":
            return LocalizedText(zhCN: "现实里最管用的一步", zhTW: "現實裡最管用的一步", en: "The Most Useful Real-World Step")
        case "spirit":
            return LocalizedText(zhCN: "你心里真正想要的", zhTW: "你心裡真正想要的", en: "What You Truly Want")
        case "chooser_core":
            return LocalizedText(zhCN: "选择时不能让步的底线", zhTW: "選擇時不能讓步的底線", en: "Your Non-Negotiable")
        case "path_a_process":
            return LocalizedText(zhCN: "选 A 走起来顺不顺", zhTW: "選 A 走起來順不順", en: "Option A: Day to Day")
        case "path_a_outcome":
            return LocalizedText(zhCN: "选 A 最后会怎样", zhTW: "選 A 最後會怎樣", en: "Option A: Where It Ends")
        case "path_b_process":
            return LocalizedText(zhCN: "选 B 走起来顺不顺", zhTW: "選 B 走起來順不順", en: "Option B: Day to Day")
        case "path_b_outcome":
            return LocalizedText(zhCN: "选 B 最后会怎样", zhTW: "選 B 最後會怎樣", en: "Option B: Where It Ends")
        case "your_heart":
            return LocalizedText(zhCN: "你在这段关系里的状态", zhTW: "你在這段關係裡的狀態", en: "Your Side of It")
        case "partner_heart":
            return LocalizedText(zhCN: "TA 心里对你的真实想法", zhTW: "TA 心裡對你的真實想法", en: "How They Really Feel")
        case "bond_core":
            return LocalizedText(zhCN: "你们现在的默契和距离", zhTW: "你們現在的默契和距離", en: "Your Chemistry Now")
        case "hidden_challenge":
            return LocalizedText(zhCN: "挡在中间的卡点", zhTW: "擋在中間的卡點", en: "The Block in Between")
        case "love_future":
            return LocalizedText(zhCN: "这段关系接下来的走向", zhTW: "這段關係接下來的走向", en: "Where This Relationship Goes")
        case "now_state":
            return LocalizedText(zhCN: "现在的情况", zhTW: "現在的情況", en: "Where Things Stand")
        case "blocker":
            return LocalizedText(zhCN: "卡在哪里", zhTW: "卡在哪裡", en: "What's Blocking It")
        case "helper":
            return LocalizedText(zhCN: "能帮上忙的", zhTW: "能幫上忙的", en: "What Can Help")
        case "advice":
            return LocalizedText(zhCN: "建议怎么做", zhTW: "建議怎麼做", en: "What To Do")
        case "possible_path":
            return LocalizedText(zhCN: "可能的走向", zhTW: "可能的走向", en: "Likely Direction")
        default:
            return fallback
        }
    }

    // MARK: - 5. Question-Driven Sub-Prompt Generation Engine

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
            resolvedChoices = resolveChoicePair(question: trimmed, topic: topic, matchedPreset: matchedPreset) ?? genericChoicePair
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
        // 1. Two-Path Choice Spread: always use the real extracted/preset options instead of placeholder labels
        if spreadId == .twoPaths {
            let optA = choices?.choiceA ?? genericChoicePair.choiceA
            let optB = choices?.choiceB ?? genericChoicePair.choiceB
            let isGenericAB = isLiteralOptionABPair(optA, optB)
            let shortA = compactChoiceBadge(optA)
            let shortB = compactChoiceBadge(optB)

            switch position.key {
            case "chooser_core":
                let q = isGenericAB
                    ? LocalizedText(
                        zhCN: "在方案 A 和方案 B 之间，你最不能让步的底线是什么？",
                        zhTW: "在方案 A 和方案 B 之間，你最不能讓步的底線是什麼？",
                        en: "Between Option A and Option B, what can you not compromise on?"
                    )
                    : LocalizedText(
                        zhCN: "在\(optA.zhCN)和\(optB.zhCN)之间，你最不能让步的底线是什么？",
                        zhTW: "在\(optA.zhTW)和\(optB.zhTW)之間，你最不能讓步的底線是什麼？",
                        en: "Between \(optA.en) and \(optB.en), what can you not compromise on?"
                    )
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(zhCN: "选择底线", zhTW: "選擇底線", en: "Non-Negotiable"),
                    promptQuestion: q,
                    promptHint: LocalizedText(
                        zhCN: "先想清楚哪一点绝对不能牺牲",
                        zhTW: "先想清楚哪一點絕對不能犧牲",
                        en: "Settles what matters before comparing the two"
                    )
                )

            case "path_a_process":
                let q = isGenericAB
                    ? LocalizedText(
                        zhCN: "选方案 A，实际走起来顺不顺、会遇到什么？",
                        zhTW: "選方案 A，實際走起來順不順、會遇到什麼？",
                        en: "Taking Option A, how smooth is the day to day, and what will come up?"
                    )
                    : LocalizedText(
                        zhCN: "选\(optA.zhCN)，日常推进顺不顺、会遇到什么？",
                        zhTW: "選\(optA.zhTW)，日常推進順不順、會遇到什麼？",
                        en: "Taking \(optA.en), how smooth is the day to day, and what will come up?"
                    )
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortA.zhCN)的过程",
                        zhTW: "\(shortA.zhTW)的過程",
                        en: "\(shortA.en): day to day"
                    ),
                    promptQuestion: q,
                    promptHint: LocalizedText(
                        zhCN: "预演选\(optA.zhCN)后的实际节奏和阻力",
                        zhTW: "預演選\(optA.zhTW)後的實際節奏和阻力",
                        en: "Previews the real pace and friction along \(optA.en)"
                    )
                )

            case "path_a_outcome":
                let q = isGenericAB
                    ? LocalizedText(
                        zhCN: "选方案 A，最后能拿到什么实际结果？",
                        zhTW: "選方案 A，最後能拿到什麼實際結果？",
                        en: "Taking Option A, what real result does it lead to?"
                    )
                    : LocalizedText(
                        zhCN: "选\(optA.zhCN)，最后会有什么实际结果？",
                        zhTW: "選\(optA.zhTW)，最後會有什麼實際結果？",
                        en: "Taking \(optA.en), what real result will it bring?"
                    )
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortA.zhCN)的结果",
                        zhTW: "\(shortA.zhTW)的結果",
                        en: "\(shortA.en): result"
                    ),
                    promptQuestion: q,
                    promptHint: LocalizedText(
                        zhCN: "看\(optA.zhCN)落地后的实际回报和结局",
                        zhTW: "看\(optA.zhTW)落地後的實際回報和結局",
                        en: "Shows the real payoff of \(optA.en)"
                    )
                )

            case "path_b_process":
                let q = isGenericAB
                    ? LocalizedText(
                        zhCN: "选方案 B，实际走起来顺不顺、会遇到什么？",
                        zhTW: "選方案 B，實際走起來順不順、會遇到什麼？",
                        en: "Taking Option B, how smooth is the day to day, and what will come up?"
                    )
                    : LocalizedText(
                        zhCN: "选\(optB.zhCN)，日常推进顺不顺、会遇到什么？",
                        zhTW: "選\(optB.zhTW)，日常推進順不順、會遇到什麼？",
                        en: "Taking \(optB.en), how smooth is the day to day, and what will come up?"
                    )
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortB.zhCN)的过程",
                        zhTW: "\(shortB.zhTW)的過程",
                        en: "\(shortB.en): day to day"
                    ),
                    promptQuestion: q,
                    promptHint: LocalizedText(
                        zhCN: "预演选\(optB.zhCN)后的实际节奏和阻力",
                        zhTW: "預演選\(optB.zhTW)後的實際節奏和阻力",
                        en: "Previews the real pace and friction along \(optB.en)"
                    )
                )

            case "path_b_outcome":
                let q = isGenericAB
                    ? LocalizedText(
                        zhCN: "选方案 B，最后能拿到什么实际结果？",
                        zhTW: "選方案 B，最後能拿到什麼實際結果？",
                        en: "Taking Option B, what real result does it lead to?"
                    )
                    : LocalizedText(
                        zhCN: "选\(optB.zhCN)，最后会有什么实际结果？",
                        zhTW: "選\(optB.zhTW)，最後會有什麼實際結果？",
                        en: "Taking \(optB.en), what real result will it bring?"
                    )
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortB.zhCN)的结果",
                        zhTW: "\(shortB.zhTW)的結果",
                        en: "\(shortB.en): result"
                    ),
                    promptQuestion: q,
                    promptHint: LocalizedText(
                        zhCN: "看\(optB.zhCN)落地后的长远回报和结局",
                        zhTW: "看\(optB.zhTW)落地後的長遠回報和結局",
                        en: "Reveals the long-term outcome of \(optB.en)"
                    )
                )

            default:
                break
            }
        }

        // 2. Curated overrides for specific high-frequency presets
        if let presetId,
           let curated = curatedPresetSlotPrompt(presetId: presetId, position: position) {
            return curated
        }

        // 3. Subject-anchored sub-questions for all other spreads
        let subj = focusSubject
        switch position.key {
        case "daily_core":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "核心提醒", zhTW: "核心提醒", en: "Core Reminder"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "\(subj.zhCN)，今天最该记住的一句提醒是什么？",
                        zhTW: "\(subj.zhTW)，今天最該記住的一句提醒是什麼？",
                        en: "For \(subj.en), what single reminder matters most today?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "一张牌直接点出今天最该抓的重点",
                    zhTW: "一張牌直接點出今天最該抓的重點",
                    en: "One card pointing straight to today's main priority"
                )
            )

        case "yes_no_verdict":
            if let choices, !isLiteralOptionABPair(choices.choiceA, choices.choiceB) {
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(zhCN: "直接拍板", zhTW: "直接拍板", en: "Quick Call"),
                    promptQuestion: LocalizedText(
                        zhCN: "在\(choices.choiceA.zhCN)和\(choices.choiceB.zhCN)之间，眼下更该倾向哪一边？",
                        zhTW: "在\(choices.choiceA.zhTW)和\(choices.choiceB.zhTW)之間，眼下更該傾向哪一邊？",
                        en: "Between \(choices.choiceA.en) and \(choices.choiceB.en), which way should you lean right now?"
                    ),
                    promptHint: LocalizedText(
                        zhCN: "直接给出眼下更有胜算的倾向和一个关键动作",
                        zhTW: "直接給出眼下更有勝算的傾向和一個關鍵動作",
                        en: "A direct lean and one key move"
                    )
                )
            }
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "直接结论", zhTW: "直接結論", en: "Direct Answer"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "\(subj.zhCN)，能不能成，最关键的条件是什么？",
                        zhTW: "\(subj.zhTW)，能不能成，最關鍵的條件是什麼？",
                        en: "For \(subj.en), will it work out, and what is the deciding condition?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "直接给出倾向，并点出决定成败的条件",
                    zhTW: "直接給出傾向，並點出決定成敗的條件",
                    en: "Gives a clear lean and the condition that decides it"
                )
            )

        case "past":
            if let choices, !isLiteralOptionABPair(choices.choiceA, choices.choiceB) {
                let shortA = compactChoiceBadge(choices.choiceA)
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortA.zhCN)的利弊",
                        zhTW: "\(shortA.zhTW)的利弊",
                        en: "\(shortA.en): pros and cons"
                    ),
                    promptQuestion: LocalizedText(
                        zhCN: "如果选择\(choices.choiceA.zhCN)，主要的助力和现实阻力是什么？",
                        zhTW: "如果選擇\(choices.choiceA.zhTW)，主要的助力和現實阻力是什麼？",
                        en: "If you choose \(choices.choiceA.en), what tailwinds and friction await?"
                    ),
                    promptHint: LocalizedText(
                        zhCN: "看清走第一条路的顺风和代价",
                        zhTW: "看清走第一條路的順風和代價",
                        en: "Weighs the momentum and trade-offs of the first option"
                    )
                )
            }
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "深层起因", zhTW: "深層起因", en: "Root Cause"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "\(subj.zhCN)，背后的起因和前期基础是什么？",
                        zhTW: "\(subj.zhTW)，背後的起因和前期基礎是什麼？",
                        en: "For \(subj.en), what underlying cause shaped where things stand?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "看清推动现在局面的前因",
                    zhTW: "看清推動現在局面的前因",
                    en: "Shows the background behind today's situation"
                )
            )

        case "present":
            if let choices, !isLiteralOptionABPair(choices.choiceA, choices.choiceB) {
                let shortB = compactChoiceBadge(choices.choiceB)
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(
                        zhCN: "\(shortB.zhCN)的利弊",
                        zhTW: "\(shortB.zhTW)的利弊",
                        en: "\(shortB.en): pros and cons"
                    ),
                    promptQuestion: LocalizedText(
                        zhCN: "如果选择\(choices.choiceB.zhCN)，主要的助力和现实阻力是什么？",
                        zhTW: "如果選擇\(choices.choiceB.zhTW)，主要的助力和現實阻力是什麼？",
                        en: "If you choose \(choices.choiceB.en), what tailwinds and friction await?"
                    ),
                    promptHint: LocalizedText(
                        zhCN: "看清走第二条路的顺风和代价",
                        zhTW: "看清走第二條路的順風和代價",
                        en: "Weighs the momentum and trade-offs of the second option"
                    )
                )
            }
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "眼下关键", zhTW: "眼下關鍵", en: "Key Lever"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "针对\(subj.zhCN)，现在最该抓准哪一步？",
                        zhTW: "針對\(subj.zhTW)，現在最該抓準哪一步？",
                        en: "To move \(subj.en) forward, which step matters most right now?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "点出眼下最能扭转局面的一步",
                    zhTW: "點出眼下最能扭轉局面的一步",
                    en: "Points to the move with the most impact now"
                )
            )

        case "future":
            if let choices, !isLiteralOptionABPair(choices.choiceA, choices.choiceB) {
                return GeneratedSlotPrompt(
                    positionIndex: position.index,
                    positionKey: position.key,
                    badgeLabel: LocalizedText(zhCN: "拍板方向", zhTW: "拍板方向", en: "Best Direction"),
                    promptQuestion: LocalizedText(
                        zhCN: "综合\(choices.choiceA.zhCN)和\(choices.choiceB.zhCN)的得失，最终更该往哪边走？",
                        zhTW: "綜合\(choices.choiceA.zhTW)和\(choices.choiceB.zhTW)的得失，最終更該往哪邊走？",
                        en: "Weighing \(choices.choiceA.en) against \(choices.choiceB.en), which way should you finally go?"
                    ),
                    promptHint: LocalizedText(
                        zhCN: "结合两边的得失，给出最后的方向",
                        zhTW: "結合兩邊的得失，給出最後的方向",
                        en: "Combines both sides into one direction"
                    )
                )
            }
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "最终结果", zhTW: "最終結果", en: "Final Outcome"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "顺着\(subj.zhCN)往下走，最后会落在哪里？",
                        zhTW: "順著\(subj.zhTW)往下走，最後會落在哪裡？",
                        en: "As \(subj.en) unfolds, where does it finally land?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "预判接下来的走向和落点",
                    zhTW: "預判接下來的走向和落點",
                    en: "Projects the likely direction and landing point"
                )
            )

        case "mind":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "纠结的念头", zhTW: "糾結的念頭", en: "Mental Knot"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "关于\(subj.zhCN)，你脑子里反复放不下的是什么？",
                        zhTW: "關於\(subj.zhTW)，你腦子裡反覆放不下的是什麼？",
                        en: "About \(subj.en), what thought keeps looping in your head?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "把反复想的念头和实际情况分开",
                    zhTW: "把反覆想的念頭和實際情況分開",
                    en: "Separates looping thoughts from what is actually happening"
                )
            )

        case "body":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "现实行动", zhTW: "現實行動", en: "Real Action"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "想在现实里改善\(subj.zhCN)，最管用的一步是什么？",
                        zhTW: "想在現實裡改善\(subj.zhTW)，最管用的一步是什麼？",
                        en: "To improve \(subj.en) in real life, what concrete step works best?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "给出今天就能动手的具体行动",
                    zhTW: "給出今天就能動手的具體行動",
                    en: "A concrete action you can start today"
                )
            )

        case "spirit":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "真正想要的", zhTW: "真正想要的", en: "True Desire"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "抛开顾虑，关于\(subj.zhCN)，你内心真正想要的是什么？",
                        zhTW: "拋開顧慮，關於\(subj.zhTW)，你內心真正想要的是什麼？",
                        en: "Setting worries aside, what do you truly want regarding \(subj.en)?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "看清心底真正在意的那一点",
                    zhTW: "看清心底真正在意的那一點",
                    en: "Reveals what you genuinely care about underneath"
                )
            )

        case "your_heart":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "你的状态", zhTW: "你的狀態", en: "Your Side"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "关于\(subj.zhCN)，你在这段关系里是什么状态，有什么期待？",
                        zhTW: "關於\(subj.zhTW)，你在這段關係裡是什麼狀態，有什麼期待？",
                        en: "About \(subj.en), how are you really showing up in this relationship, and what do you hope for?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "看清你的投入、顾虑和真实需求",
                    zhTW: "看清你的投入、顧慮和真實需求",
                    en: "Shows your effort, worries, and real needs"
                )
            )

        case "partner_heart":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "TA 的想法", zhTW: "TA 的想法", en: "Their View"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "关于\(subj.zhCN)，TA 心里现在怎么看你？",
                        zhTW: "關於\(subj.zhTW)，TA 心裡現在怎麼看你？",
                        en: "About \(subj.en), how do they really see you right now?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "看对方没说出口的真实态度",
                    zhTW: "看對方沒說出口的真實態度",
                    en: "Reads the attitude they haven't said out loud"
                )
            )

        case "bond_core":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "当下默契", zhTW: "當下默契", en: "Chemistry"),
                promptQuestion: LocalizedText(
                    zhCN: "你们两个人现在相处起来是什么感觉，距离有多远？",
                    zhTW: "你們兩個人現在相處起來是什麼感覺，距離有多遠？",
                    en: "How does being together feel right now, and how far apart do you feel?"
                ),
                promptHint: LocalizedText(
                    zhCN: "看看现在的互动热度和距离感",
                    zhTW: "看看現在的互動熱度和距離感",
                    en: "Shows current closeness and warmth"
                )
            )

        case "hidden_challenge":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "核心卡点", zhTW: "核心卡點", en: "Main Block"),
                promptQuestion: LocalizedText(
                    zhCN: "挡在你们之间、最需要先解开的是什么？",
                    zhTW: "擋在你們之間、最需要先解開的是什麼？",
                    en: "What unspoken issue is holding you two back the most?"
                ),
                promptHint: LocalizedText(
                    zhCN: "指出最容易引起误会或停滞的地方",
                    zhTW: "指出最容易引起誤會或停滯的地方",
                    en: "Points to what causes misunderstanding or stalling"
                )
            )

        case "love_future":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "关系走向", zhTW: "關係走向", en: "Where It Goes"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "关于\(subj.zhCN)，这段关系接下来会往哪里走？",
                        zhTW: "關於\(subj.zhTW)，這段關係接下來會往哪裡走？",
                        en: "About \(subj.en), where is this relationship heading next?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "看这段关系接下来大致的走势",
                    zhTW: "看這段關係接下來大致的走勢",
                    en: "Shows the likely direction of the relationship"
                )
            )

        case "now_state":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "现状", zhTW: "現狀", en: "Current State"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "关于\(subj.zhCN)，眼下实际是什么情况？",
                        zhTW: "關於\(subj.zhTW)，眼下實際是什麼情況？",
                        en: "For \(subj.en), what is the real situation right now?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "先看清起点在哪里",
                    zhTW: "先看清起點在哪裡",
                    en: "Shows the real starting point"
                )
            )

        case "blocker":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "卡点", zhTW: "卡點", en: "Blocker"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "\(subj.zhCN)，最挡路、最费劲的是什么？",
                        zhTW: "\(subj.zhTW)，最擋路、最費勁的是什麼？",
                        en: "For \(subj.en), what is the main thing in the way?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "找出最拖慢进度的那个点",
                    zhTW: "找出最拖慢進度的那個點",
                    en: "Points to what is slowing things down most"
                )
            )

        case "helper":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "能借的力", zhTW: "能借的力", en: "What Can Help"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "\(subj.zhCN)，手里或身边有哪些条件能帮上忙？",
                        zhTW: "\(subj.zhTW)，手裡或身邊有哪些條件能幫上忙？",
                        en: "For \(subj.en), which resources or people can help?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "看看哪些已经站在你这边",
                    zhTW: "看看哪些已經站在你這邊",
                    en: "Finds what is already working in your favor"
                )
            )

        case "advice":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "建议怎么做", zhTW: "建議怎麼做", en: "What To Do"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "\(subj.zhCN)，接下来最值得做的一件具体事是什么？",
                        zhTW: "\(subj.zhTW)，接下來最值得做的一件具體事是什麼？",
                        en: "For \(subj.en), what concrete step is most worth taking next?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "落到这周就能做的一件事",
                    zhTW: "落到這週就能做的一件事",
                    en: "Something you can actually do this week"
                )
            )

        case "possible_path":
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "可能的走向", zhTW: "可能的走向", en: "Likely Direction"),
                promptQuestion: hasSpecificQuestion
                    ? LocalizedText(
                        zhCN: "\(subj.zhCN)，照现在的势头，大概会走到哪里？",
                        zhTW: "\(subj.zhTW)，照現在的勢頭，大概會走到哪裡？",
                        en: "For \(subj.en), where is this likely heading if things keep going this way?"
                    )
                    : plainSlotRoleTitle(positionKey: position.key, fallback: position.title),
                promptHint: LocalizedText(
                    zhCN: "按现在的势头看结果大概落在哪",
                    zhTW: "按現在的勢頭看結果大概落在哪",
                    en: "Shows where the current trend leads"
                )
            )

        default:
            // Celtic Cross (cc_*) or custom classic spread positions
            let cleanTitle = stripLeadingNumberPrefix(from: position.title)
            let promptQ = hasSpecificQuestion
                ? LocalizedText(
                    zhCN: "关于\(subj.zhCN)，\(cleanTitle.zhCN)：\(position.description.zhCN)",
                    zhTW: "關於\(subj.zhTW)，\(cleanTitle.zhTW)：\(position.description.zhTW)",
                    en: "For \(subj.en), \(cleanTitle.en): \(position.description.en)"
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
        // general_1: 最近有什么机会要抓，有什么坑要躲？
        case ("general_1", "past"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "潜在的坑", zhTW: "潛在的坑", en: "Pitfall"),
                promptQuestion: LocalizedText(
                    zhCN: "最近最容易忽略、需要提前留意的坑是什么？",
                    zhTW: "最近最容易忽略、需要提前留意的坑是什麼？",
                    en: "What pitfall am I most likely to overlook right now?"
                ),
                promptHint: LocalizedText(
                    zhCN: "找出正在悄悄消耗精力的旧习惯",
                    zhTW: "找出正在悄悄消耗精力的舊習慣",
                    en: "Exposes the old habit quietly draining your energy"
                )
            )
        case ("general_1", "present"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "值得抓的机会", zhTW: "值得抓的機會", en: "Opportunity"),
                promptQuestion: LocalizedText(
                    zhCN: "眼下已经冒出来、最值得抓住的机会是什么？",
                    zhTW: "眼下已經冒出來、最值得抓住的機會是什麼？",
                    en: "What emerging opportunity is most worth grabbing right now?"
                ),
                promptHint: LocalizedText(
                    zhCN: "锁定当下最有突破价值的机会",
                    zhTW: "鎖定當下最有突破價值的機會",
                    en: "Pinpoints the opening with the most upside in front of you"
                )
            )
        case ("general_1", "future"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "抓住之后", zhTW: "抓住之後", en: "If You Act"),
                promptQuestion: LocalizedText(
                    zhCN: "避开那个坑、抓住这个机会之后，接下来会怎样？",
                    zhTW: "避開那個坑、抓住這個機會之後，接下來會怎樣？",
                    en: "Once I avoid that pitfall and act on the opening, what comes next?"
                ),
                promptHint: LocalizedText(
                    zhCN: "看调整发力点之后的新局面",
                    zhTW: "看調整發力點之後的新局面",
                    en: "Shows the payoff after recalibrating focus"
                )
            )

        // career_1: 工作或学业卡住了，问题出在哪，怎么破？
        case ("career_1", "past"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "卡住的根源", zhTW: "卡住的根源", en: "Root of the Stall"),
                promptQuestion: LocalizedText(
                    zhCN: "工作或学业卡住了，真正的问题根源出在哪里？",
                    zhTW: "工作或學業卡住了，真正的問題根源出在哪裡？",
                    en: "Why am I stuck at work or school, and what is the real root?"
                ),
                promptHint: LocalizedText(
                    zhCN: "找出让你使不上劲的底层原因",
                    zhTW: "找出讓你使不上勁的底層原因",
                    en: "Identifies the real bottleneck holding progress back"
                )
            )
        case ("career_1", "present"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "破局的抓手", zhTW: "破局的抓手", en: "The Lever"),
                promptQuestion: LocalizedText(
                    zhCN: "想打破眼前的瓶颈，现在最该从哪件事切入？",
                    zhTW: "想打破眼前的瓶頸，現在最該從哪件事切入？",
                    en: "What concrete lever should I pull right now to break through?"
                ),
                promptHint: LocalizedText(
                    zhCN: "给出最直接有效的切入点",
                    zhTW: "給出最直接有效的切入點",
                    en: "Reveals your most effective breakthrough move"
                )
            )
        case ("career_1", "future"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "破局之后", zhTW: "破局之後", en: "After the Shift"),
                promptQuestion: LocalizedText(
                    zhCN: "顺着这个方向推进，工作或学业会迎来什么变化？",
                    zhTW: "順著這個方向推進，工作或學業會迎來什麼變化？",
                    en: "After applying this shift, how will my work or study move forward?"
                ),
                promptHint: LocalizedText(
                    zhCN: "看跨过瓶颈后可能出现的新阶段",
                    zhTW: "看跨過瓶頸後可能出現的新階段",
                    en: "Shows the momentum waiting past the plateau"
                )
            )

        // wealth_1: 最近钱上有什么机会，又有什么要防的？
        case ("wealth_1", "past"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "漏财的隐患", zhTW: "漏財的隱患", en: "Money Leak"),
                promptQuestion: LocalizedText(
                    zhCN: "近期钱上最需要提前避开的漏财隐患是什么？",
                    zhTW: "近期錢上最需要提前避開的漏財隱患是什麼？",
                    en: "What money leak or hidden risk should I guard against right now?"
                ),
                promptHint: LocalizedText(
                    zhCN: "排查冲动花钱或高风险的地方",
                    zhTW: "排查衝動花錢或高風險的地方",
                    en: "Flags avoidable drains on your money"
                )
            )
        case ("wealth_1", "present"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "进账的机会", zhTW: "進帳的機會", en: "Income Chance"),
                promptQuestion: LocalizedText(
                    zhCN: "眼下最值得发力的增收机会在哪里？",
                    zhTW: "眼下最值得發力的增收機會在哪裡？",
                    en: "Where does my strongest income opportunity sit right now?"
                ),
                promptHint: LocalizedText(
                    zhCN: "找出最容易带来收入的方向",
                    zhTW: "找出最容易帶來收入的方向",
                    en: "Highlights the best avenue for growing income"
                )
            )
        case ("wealth_1", "future"):
            return GeneratedSlotPrompt(
                positionIndex: position.index,
                positionKey: position.key,
                badgeLabel: LocalizedText(zhCN: "财运的走向", zhTW: "財運的走向", en: "Money Trend"),
                promptQuestion: LocalizedText(
                    zhCN: "攻守都顾到之后，近期的财运大概会是什么样？",
                    zhTW: "攻守都顧到之後，近期的財運大概會是什麼樣？",
                    en: "How will my overall financial trend land over the coming period?"
                ),
                promptHint: LocalizedText(
                    zhCN: "看近期现金流和收益的整体走向",
                    zhTW: "看近期現金流和收益的整體走向",
                    en: "Projects your upcoming financial stability and flow"
                )
            )

        default:
            return nil
        }
    }

    // MARK: - Preset Catalog Lookup & Natural-Language Clause Extraction

    private static let presetProfiles: [PresetDecompositionProfile] = [
        PresetDecompositionProfile(
            presetId: "general_0",
            focusSubject: LocalizedText(zhCN: "心里挂着的这件事", zhTW: "心裡掛著的這件事", en: "the matter on your mind")
        ),
        PresetDecompositionProfile(
            presetId: "general_1",
            focusSubject: LocalizedText(zhCN: "近期的机会和坑", zhTW: "近期的機會和坑", en: "recent chances and pitfalls")
        ),
        PresetDecompositionProfile(
            presetId: "general_2",
            focusSubject: LocalizedText(zhCN: "下个月的精力重点", zhTW: "下個月的精力重點", en: "next month's energy focus")
        ),
        PresetDecompositionProfile(
            presetId: "general_3",
            focusSubject: LocalizedText(zhCN: "眼前的处境", zhTW: "眼前的處境", en: "your current situation")
        ),
        PresetDecompositionProfile(
            presetId: "love_0",
            focusSubject: LocalizedText(zhCN: "TA 的真实想法和卡点", zhTW: "TA 的真實想法和卡點", en: "their true feelings and the block")
        ),
        PresetDecompositionProfile(
            presetId: "love_1",
            focusSubject: LocalizedText(zhCN: "这段感情还有没有机会", zhTW: "這段感情還有沒有機會", en: "whether this relationship still has a chance")
        ),
        PresetDecompositionProfile(
            presetId: "love_2",
            focusSubject: LocalizedText(zhCN: "主动联系还是先等等", zhTW: "主動聯繫還是先等等", en: "reaching out vs. waiting"),
            choiceA: LocalizedText(zhCN: "主动找 TA", zhTW: "主動找 TA", en: "Reach Out"),
            choiceB: LocalizedText(zhCN: "先等等", zhTW: "先等等", en: "Wait a While")
        ),
        PresetDecompositionProfile(
            presetId: "love_3",
            focusSubject: LocalizedText(zhCN: "近期的新缘分", zhTW: "近期的新緣分", en: "a new connection soon")
        ),
        PresetDecompositionProfile(
            presetId: "career_0",
            focusSubject: LocalizedText(zhCN: "准备中的面试或项目", zhTW: "準備中的面試或專案", en: "the interview or project you're preparing for")
        ),
        PresetDecompositionProfile(
            presetId: "career_1",
            focusSubject: LocalizedText(zhCN: "工作或学业的卡点", zhTW: "工作或學業的卡點", en: "the block in your work or studies")
        ),
        PresetDecompositionProfile(
            presetId: "career_2",
            focusSubject: LocalizedText(zhCN: "跳槽还是留在原岗位", zhTW: "跳槽還是留在原崗位", en: "switching jobs vs. staying"),
            choiceA: LocalizedText(zhCN: "跳槽去新公司", zhTW: "跳槽去新公司", en: "Switch Jobs"),
            choiceB: LocalizedText(zhCN: "留在现在的岗位", zhTW: "留在現在的崗位", en: "Stay Where I Am")
        ),
        PresetDecompositionProfile(
            presetId: "career_3",
            focusSubject: LocalizedText(zhCN: "未来三个月的职场重点", zhTW: "未來三個月的職場重點", en: "the next three months' career priority")
        ),
        PresetDecompositionProfile(
            presetId: "wealth_0",
            focusSubject: LocalizedText(zhCN: "眼前这笔钱的花或投", zhTW: "眼前這筆錢的花或投", en: "this spending or investment")
        ),
        PresetDecompositionProfile(
            presetId: "wealth_1",
            focusSubject: LocalizedText(zhCN: "近期的财运和风险", zhTW: "近期的財運和風險", en: "upcoming money flow and risk")
        ),
        PresetDecompositionProfile(
            presetId: "wealth_2",
            focusSubject: LocalizedText(zhCN: "存钱还是做副业", zhTW: "存錢還是做副業", en: "saving vs. a side income"),
            choiceA: LocalizedText(zhCN: "稳稳存钱", zhTW: "穩穩存錢", en: "Save Steadily"),
            choiceB: LocalizedText(zhCN: "做副业", zhTW: "做副業", en: "Start a Side Income")
        ),
        PresetDecompositionProfile(
            presetId: "wealth_3",
            focusSubject: LocalizedText(zhCN: "手头紧的调整", zhTW: "手頭緊的調整", en: "easing money pressure")
        ),
        PresetDecompositionProfile(
            presetId: "decision_0",
            focusSubject: LocalizedText(zhCN: "方案 A 和方案 B 的选择", zhTW: "方案 A 和方案 B 的選擇", en: "Option A vs. Option B"),
            choiceA: LocalizedText(zhCN: "方案 A", zhTW: "方案 A", en: "Option A"),
            choiceB: LocalizedText(zhCN: "方案 B", zhTW: "方案 B", en: "Option B")
        ),
        PresetDecompositionProfile(
            presetId: "decision_1",
            focusSubject: LocalizedText(zhCN: "现在出手还是暂缓", zhTW: "現在出手還是暫緩", en: "acting now vs. waiting"),
            choiceA: LocalizedText(zhCN: "果断出手推进", zhTW: "果斷出手推進", en: "Act Decisively Now"),
            choiceB: LocalizedText(zhCN: "暂缓等待时机", zhTW: "暫緩等待時機", en: "Wait for Better Timing")
        ),
        PresetDecompositionProfile(
            presetId: "decision_2",
            focusSubject: LocalizedText(zhCN: "继续坚持还是及时收手", zhTW: "繼續堅持還是及時收手", en: "keeping at it vs. letting go"),
            choiceA: LocalizedText(zhCN: "继续坚持投入", zhTW: "繼續堅持投入", en: "Keep Investing"),
            choiceB: LocalizedText(zhCN: "及时收手止损", zhTW: "及時收手止損", en: "Let Go Cleanly")
        ),
        PresetDecompositionProfile(
            presetId: "decision_3",
            focusSubject: LocalizedText(zhCN: "现在改变还是维持现状", zhTW: "現在改變還是維持現狀", en: "changing now vs. staying put"),
            choiceA: LocalizedText(zhCN: "现在就改", zhTW: "現在就改", en: "Make the Change Now"),
            choiceB: LocalizedText(zhCN: "维持现状", zhTW: "維持現狀", en: "Stay Put")
        ),
        PresetDecompositionProfile(
            presetId: "growth_0",
            focusSubject: LocalizedText(zhCN: "近期的焦虑和内耗", zhTW: "近期的焦慮和內耗", en: "recent anxiety and overthinking")
        ),
        PresetDecompositionProfile(
            presetId: "growth_1",
            focusSubject: LocalizedText(zhCN: "眼前困扰背后的提醒", zhTW: "眼前困擾背後的提醒", en: "the lesson behind what's troubling you")
        ),
        PresetDecompositionProfile(
            presetId: "growth_2",
            focusSubject: LocalizedText(zhCN: "被忽略的内在优势", zhTW: "被忽略的內在優勢", en: "your overlooked inner strengths")
        ),
        PresetDecompositionProfile(
            presetId: "growth_3",
            focusSubject: LocalizedText(zhCN: "想法、行动和内心渴望的对齐", zhTW: "想法、行動和內心渴望的對齊", en: "aligning thoughts, actions, and desire")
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

    /// Plain "Option A / Option B" pair, used only when the user has not named their options.
    private static var genericChoicePair: (choiceA: LocalizedText, choiceB: LocalizedText) {
        (
            LocalizedText(zhCN: "方案 A", zhTW: "方案 A", en: "Option A"),
            LocalizedText(zhCN: "方案 B", zhTW: "方案 B", en: "Option B")
        )
    }

    /// The two options of a real choice question. Returns nil when the question does not offer a choice,
    /// so callers never invent options. Decision-topic questions always compare two options.
    private static func resolveChoicePair(
        question: String,
        topic: ReadingTopic,
        matchedPreset: PresetDecompositionProfile? = nil
    ) -> (choiceA: LocalizedText, choiceB: LocalizedText)? {
        let preset = matchedPreset ?? matchPresetProfile(for: question)
        if let a = preset?.choiceA, let b = preset?.choiceB {
            return (a, b)
        }

        if let extracted = extractCustomTwoChoicePair(from: question) {
            return extracted
        }

        return topic == .decision ? genericChoicePair : nil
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
            return genericChoicePair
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

    /// Removes a leading "1" / "1." / "1 " style ordinal from position titles.
    private static func stripLeadingNumberPrefix(from title: LocalizedText) -> LocalizedText {
        func clean(_ s: String) -> String {
            var rest = Substring(s.trimmingCharacters(in: .whitespacesAndNewlines))
            guard let firstChar = rest.first, firstChar.isNumber else { return s }
            while let c = rest.first, c.isNumber { rest = rest.dropFirst() }
            while let c = rest.first, ".、· ".contains(c) { rest = rest.dropFirst() }
            return String(rest)
        }
        return LocalizedText(zhCN: clean(title.zhCN), zhTW: clean(title.zhTW), en: clean(title.en))
    }
}

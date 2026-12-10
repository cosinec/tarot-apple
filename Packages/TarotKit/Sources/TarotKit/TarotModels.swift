import Foundation

public enum ArcanaType: String, Codable, Sendable, CaseIterable {
    case major
    case minor
}

public enum TarotSuit: String, Codable, Sendable, CaseIterable, Identifiable {
    case major
    case wands
    case cups
    case swords
    case pentacles

    public var id: String { rawValue }

    public var localizedName: LocalizedText {
        switch self {
        case .major:
            return LocalizedText(zhCN: "大阿卡纳", zhTW: "大阿爾克那", en: "Major Arcana")
        case .wands:
            return LocalizedText(zhCN: "权杖", zhTW: "權杖", en: "Wands")
        case .cups:
            return LocalizedText(zhCN: "圣杯", zhTW: "聖杯", en: "Cups")
        case .swords:
            return LocalizedText(zhCN: "宝剑", zhTW: "寶劍", en: "Swords")
        case .pentacles:
            return LocalizedText(zhCN: "星币", zhTW: "錢幣", en: "Pentacles")
        }
    }

    public var defaultElement: TarotElement {
        switch self {
        case .major: return .spirit
        case .wands: return .fire
        case .cups: return .water
        case .swords: return .air
        case .pentacles: return .earth
        }
    }
}

public enum TarotElement: String, Codable, Sendable, CaseIterable, Identifiable {
    case fire
    case water
    case air
    case earth
    case spirit

    public var id: String { rawValue }

    public var localizedName: LocalizedText {
        switch self {
        case .fire:
            return LocalizedText(zhCN: "火元素", zhTW: "火元素", en: "Fire")
        case .water:
            return LocalizedText(zhCN: "水元素", zhTW: "水元素", en: "Water")
        case .air:
            return LocalizedText(zhCN: "风元素", zhTW: "風元素", en: "Air")
        case .earth:
            return LocalizedText(zhCN: "土元素", zhTW: "土元素", en: "Earth")
        case .spirit:
            return LocalizedText(zhCN: "以太灵性", zhTW: "以太靈性", en: "Spirit")
        }
    }

    public var symbolName: String {
        switch self {
        case .fire: return "flame.fill"
        case .water: return "drop.fill"
        case .air: return "wind"
        case .earth: return "leaf.fill"
        case .spirit: return "sparkles"
        }
    }
}

public enum CardOrientation: String, Codable, Sendable, CaseIterable {
    case upright
    case reversed

    public var localizedName: LocalizedText {
        switch self {
        case .upright:
            return LocalizedText(zhCN: "正位", zhTW: "正位", en: "Upright")
        case .reversed:
            return LocalizedText(zhCN: "逆位", zhTW: "逆位", en: "Reversed")
        }
    }
}

public enum ReadingTopic: String, Codable, Sendable, CaseIterable, Identifiable {
    case general
    case love
    case career
    case wealth
    case decision
    case growth

    public var id: String { rawValue }

    public var localizedName: LocalizedText {
        switch self {
        case .general:
            return LocalizedText(zhCN: "综合指引", zhTW: "綜合指引", en: "General")
        case .love:
            return LocalizedText(zhCN: "感情关系", zhTW: "感情關係", en: "Love")
        case .career:
            return LocalizedText(zhCN: "事业学业", zhTW: "事業學業", en: "Career")
        case .wealth:
            return LocalizedText(zhCN: "财富机遇", zhTW: "財富機遇", en: "Wealth")
        case .decision:
            return LocalizedText(zhCN: "二选一抉择", zhTW: "二選一抉擇", en: "Crossroads")
        case .growth:
            return LocalizedText(zhCN: "内在成长", zhTW: "內在成長", en: "Growth")
        }
    }

    public var beginnerSubtitle: LocalizedText {
        switch self {
        case .general:
            return LocalizedText(
                zhCN: "近期运势走向 · 心中拿不准的事 · 获取清晰方向",
                zhTW: "近期運勢走向 · 心中拿不準的事 · 獲取清晰方向",
                en: "Near-term direction · Anything on your mind · Clear next steps"
            )
        case .love:
            return LocalizedText(
                zhCN: "暗恋暧昧 · 对方真实心意 · 感情发展与复合契机",
                zhTW: "暗戀曖昧 · 對方真實心意 · 感情發展與復合契機",
                en: "Mutual feelings · Relationship trajectory · Crush or reconnection"
            )
        case .career:
            return LocalizedText(
                zhCN: "工作瓶颈突破 · 面试考试结果 · 跳槽晋升与项目推进",
                zhTW: "工作瓶頸突破 · 面試考試結果 · 跳槽晉升與項目推進",
                en: "Career growth · Interviews & exams · Job moves & project breakthroughs"
            )
        case .wealth:
            return LocalizedText(
                zhCN: "正财副业机遇 · 投资消费取舍 · 改善财务卡点",
                zhTW: "正財副業機遇 · 投資消費取捨 · 改善財務卡點",
                en: "Income opportunities · Spending & investing · Removing money blocks"
            )
        case .decision:
            return LocalizedText(
                zhCN: "去或留 · 选 A 还是选 B · 看清两条路的真实得失",
                zhTW: "去或留 · 選 A 還是選 B · 看清兩條路的真實得失",
                en: "Stay or go · Option A vs Option B · Compare outcomes before choosing"
            )
        case .growth:
            return LocalizedText(
                zhCN: "缓解焦虑内耗 · 厘清情绪卡点 · 找回内心平静与力量",
                zhTW: "緩解焦慮內耗 · 釐清情緒卡點 · 找回內心平靜與力量",
                en: "Ease overthinking · Untangle emotional blocks · Restore inner calm"
            )
        }
    }

    public var questionInputPlaceholder: LocalizedText {
        switch self {
        case .general:
            return LocalizedText(
                zhCN: "写下你此刻最想问的一件事（如：我担心的这件事能顺利解决吗？）",
                zhTW: "寫下你此刻最想問的一件事（如：我擔心的這件事能順利解決嗎？）",
                en: "Type what you want answered (e.g., Will the issue on my mind work out smoothly?)"
            )
        case .love:
            return LocalizedText(
                zhCN: "写下你的感情问题（如：TA心里是怎么看我的？我们接下来会如何发展？）",
                zhTW: "寫下你的感情問題（如：TA心裡是怎麼看我的？我們接下來會如何發展？）",
                en: "Ask your relationship question (e.g., How do they truly feel about me right now?)"
            )
        case .career:
            return LocalizedText(
                zhCN: "写下职场或学业问题（如：这次面试能过吗？现在该跳槽还是留下来？）",
                zhTW: "寫下職場或學業問題（如：這次面試能過嗎？現在該跳槽還是留下來？）",
                en: "Ask about work or study (e.g., Will this interview succeed, or should I take the new offer?)"
            )
        case .wealth:
            return LocalizedText(
                zhCN: "写下财务或合作问题（如：这笔钱值得投吗？近期如何提升收入？）",
                zhTW: "寫下財務或合作問題（如：這筆錢值得投嗎？近期如何提升收入？）",
                en: "Ask a financial question (e.g., Is this commitment worth it, or how can I grow my income?)"
            )
        case .decision:
            return LocalizedText(
                zhCN: "写下你纠结的两个选择（如：选方案 A 还是方案 B 更适合我？）",
                zhTW: "寫下你糾結的兩個選擇（如：選方案 A 還是方案 B 更適合我？）",
                en: "Describe the two choices you are weighing (e.g., Path A or Path B—which suits me better?)"
            )
        case .growth:
            return LocalizedText(
                zhCN: "写下你的情绪或困惑（如：我最近为什么这么焦虑，该如何调整出来？）",
                zhTW: "寫下你的情緒或困惑（如：我最近為什麼這麼焦慮，該如何調整出來？）",
                en: "Share what feels heavy inside (e.g., Why do I feel stuck, and how can I regain peace?)"
            )
        }
    }

    public var systemImage: String {
        switch self {
        case .general: return "sparkles"
        case .love: return "heart.fill"
        case .career: return "briefcase.fill"
        case .wealth: return "diamond.fill"
        case .decision: return "arrow.triangle.branch"
        case .growth: return "moon.stars.fill"
        }
    }

    /// Balanced 4-character pill label so all 6 topic pills render at full legible size without shrinking.
    public var sanctuaryPillName: LocalizedText {
        switch self {
        case .general:
            return LocalizedText(zhCN: "综合指引", zhTW: "綜合指引", en: "General")
        case .love:
            return LocalizedText(zhCN: "感情关系", zhTW: "感情關係", en: "Love")
        case .career:
            return LocalizedText(zhCN: "事业学业", zhTW: "事業學業", en: "Career")
        case .wealth:
            return LocalizedText(zhCN: "财富机遇", zhTW: "財富機遇", en: "Wealth")
        case .decision:
            return LocalizedText(zhCN: "双向抉择", zhTW: "雙向抉擇", en: "Choices")
        case .growth:
            return LocalizedText(zhCN: "内在成长", zhTW: "內在成長", en: "Growth")
        }
    }

    /// Concise 1-line poetic whisper displayed beneath the Sanctuary hero prompt.
    public var sanctuaryWhisper: LocalizedText {
        switch self {
        case .general:
            return LocalizedText(zhCN: "近期走向与破局方向", zhTW: "近期走向與破局方向", en: "Near-term direction & clarity")
        case .love:
            return LocalizedText(zhCN: "对方心意与关系走向", zhTW: "對方心意與關係走向", en: "True feelings & where love heads")
        case .career:
            return LocalizedText(zhCN: "晋升跳槽与面试破局", zhTW: "晉升跳槽與面試破局", en: "Career moves, interviews & growth")
        case .wealth:
            return LocalizedText(zhCN: "正财机遇与投资取舍", zhTW: "正財機遇與投資取捨", en: "Opportunities & smart money choices")
        case .decision:
            return LocalizedText(zhCN: "两条路径的真实得失", zhTW: "兩條路徑的真實得失", en: "Compare two paths before choosing")
        case .growth:
            return LocalizedText(zhCN: "厘清内耗与找回力量", zhTW: "釐清內耗與找回力量", en: "Calm overthinking & restore clarity")
        }
    }

    /// Crisp, uncluttered placeholder for the Sanctuary question altar input field.
    public var sanctuaryPlaceholder: LocalizedText {
        switch self {
        case .general:
            return LocalizedText(zhCN: "写下此刻最想问的一件事…", zhTW: "寫下此刻最想問的一件事…", en: "Write the question on your mind…")
        case .love:
            return LocalizedText(zhCN: "写下你想看清的感情困惑…", zhTW: "寫下你想看清的感情困惑…", en: "Ask about love or their feelings…")
        case .career:
            return LocalizedText(zhCN: "写下职场、面试或学业问题…", zhTW: "寫下職場、面試或學業問題…", en: "Ask about career, offers, or exams…")
        case .wealth:
            return LocalizedText(zhCN: "写下财务、合作或副业问题…", zhTW: "寫下財務、合作或副業問題…", en: "Ask about money or opportunities…")
        case .decision:
            return LocalizedText(zhCN: "写下你正在纠结的两个选择…", zhTW: "寫下你正在糾結的兩個選擇…", en: "Write the two paths you're weighing…")
        case .growth:
            return LocalizedText(zhCN: "写下让你困惑或内耗的心事…", zhTW: "寫下讓你困惑或內耗的心事…", en: "Share what feels heavy inside…")
        }
    }
}

public enum YesNoPolarity: String, Codable, Sendable {
    case yes
    case no
    case neutral

    public var localizedName: LocalizedText {
        switch self {
        case .yes:
            return LocalizedText(zhCN: "偏向肯定 · Yes", zhTW: "偏向肯定 · Yes", en: "Affirmative · Yes")
        case .no:
            return LocalizedText(zhCN: "偏向暂缓 · No", zhTW: "偏向暫緩 · No", en: "Hold Back · No")
        case .neutral:
            return LocalizedText(zhCN: "视行动而定 · Maybe", zhTW: "視行動而定 · Maybe", en: "Conditional · Maybe")
        }
    }
}

/// Geometric motif identifier used by the procedural sacred-geometry card canvas renderer.
public enum SacredMotif: String, Codable, Sendable, CaseIterable {
    case sunBurst
    case crescentMoon
    case eightPointStar
    case wheelOfFate
    case infinityLemniscate
    case twinPillars
    case sacredChalice
    case crossedBlades
    case astralPentacle
    case flamingWand
    case scalesOfJustice
    case lanternHermit
    case lightningTower
    case cosmicWorld
    case sacredHeart
    case crownChariot
}

public struct CardDimensionMeaning: Codable, Sendable, Equatable {
    public let summary: LocalizedText
    public let love: LocalizedText
    public let career: LocalizedText
    public let wealth: LocalizedText
    public let advice: LocalizedText

    public init(
        summary: LocalizedText,
        love: LocalizedText,
        career: LocalizedText,
        wealth: LocalizedText,
        advice: LocalizedText
    ) {
        self.summary = summary
        self.love = love
        self.career = career
        self.wealth = wealth
        self.advice = advice
    }

    public func focusText(for topic: ReadingTopic) -> LocalizedText {
        switch topic {
        case .general: return summary
        case .love: return love
        case .career: return career
        case .wealth: return wealth
        case .decision:
            return LocalizedText(
                zhCN: "\(summary.zhCN) \(advice.zhCN)",
                zhTW: "\(summary.zhTW) \(advice.zhTW)",
                en: "\(summary.en) \(advice.en)"
            )
        case .growth: return advice
        }
    }
}

public struct TarotCard: Codable, Sendable, Equatable, Identifiable {
    public let id: String
    public let index: Int
    public let arcana: ArcanaType
    public let suit: TarotSuit
    public let number: Int
    public let roman: String
    public let element: TarotElement
    public let astrology: LocalizedText
    public let yesNoPolarity: YesNoPolarity
    public let motif: SacredMotif
    public let name: LocalizedText
    public let uprightKeywords: LocalizedList
    public let reversedKeywords: LocalizedList
    public let uprightMeaning: CardDimensionMeaning
    public let reversedMeaning: CardDimensionMeaning
    public let affirmation: LocalizedText

    public init(
        id: String,
        index: Int,
        arcana: ArcanaType,
        suit: TarotSuit,
        number: Int,
        roman: String,
        element: TarotElement,
        astrology: LocalizedText,
        yesNoPolarity: YesNoPolarity,
        motif: SacredMotif,
        name: LocalizedText,
        uprightKeywords: LocalizedList,
        reversedKeywords: LocalizedList,
        uprightMeaning: CardDimensionMeaning,
        reversedMeaning: CardDimensionMeaning,
        affirmation: LocalizedText
    ) {
        self.id = id
        self.index = index
        self.arcana = arcana
        self.suit = suit
        self.number = number
        self.roman = roman
        self.element = element
        self.astrology = astrology
        self.yesNoPolarity = yesNoPolarity
        self.motif = motif
        self.name = name
        self.uprightKeywords = uprightKeywords
        self.reversedKeywords = reversedKeywords
        self.uprightMeaning = uprightMeaning
        self.reversedMeaning = reversedMeaning
        self.affirmation = affirmation
    }

    public func keywords(for orientation: CardOrientation) -> LocalizedList {
        orientation == .upright ? uprightKeywords : reversedKeywords
    }

    public func meaning(for orientation: CardOrientation) -> CardDimensionMeaning {
        orientation == .upright ? uprightMeaning : reversedMeaning
    }
}

public enum SpreadId: String, Codable, Sendable, CaseIterable, Identifiable {
    case daily = "daily"
    case yesNo = "yes-no"
    case threeTime = "three-time"
    case threeMindBodySpirit = "three-mbs"
    case twoPaths = "two-paths"
    case loveVenus = "love-venus"
    case celticCross = "celtic-cross"

    public var id: String { rawValue }
}

public enum SpreadDifficulty: String, Codable, Sendable {
    case beginner
    case intermediate
    case master

    public var localizedName: LocalizedText {
        switch self {
        case .beginner:
            return LocalizedText(zhCN: "入门轻松", zhTW: "入門輕鬆", en: "Beginner")
        case .intermediate:
            return LocalizedText(zhCN: "进阶洞察", zhTW: "進階洞察", en: "Intermediate")
        case .master:
            return LocalizedText(zhCN: "高阶秘仪", zhTW: "高階秘儀", en: "Master")
        }
    }

    /// Beautiful UI-style signal meter bar count (`1...3`).
    public var signalBars: Int {
        switch self {
        case .beginner: return 1
        case .intermediate: return 2
        case .master: return 3
        }
    }
}

public struct SpreadPosition: Codable, Sendable, Equatable, Identifiable {
    public let index: Int
    public let key: String
    public let title: LocalizedText
    public let description: LocalizedText
    /// Normalized layout coordinates (0...1) for spatial board placement
    public let normalizedX: Double
    public let normalizedY: Double
    public let isCrossed: Bool

    public var id: Int { index }

    public init(
        index: Int,
        key: String,
        title: LocalizedText,
        description: LocalizedText,
        normalizedX: Double,
        normalizedY: Double,
        isCrossed: Bool = false
    ) {
        self.index = index
        self.key = key
        self.title = title
        self.description = description
        self.normalizedX = normalizedX
        self.normalizedY = normalizedY
        self.isCrossed = isCrossed
    }
}

public struct TarotSpread: Codable, Sendable, Equatable, Identifiable {
    public let id: SpreadId
    public let cardCount: Int
    public let difficulty: SpreadDifficulty
    public let estimatedMinutes: Int
    public let systemImage: String
    public let name: LocalizedText
    public let tagline: LocalizedText
    public let description: LocalizedText
    public let positions: [SpreadPosition]
    /// Optional entitlement tier when future membership gating is activated
    public let reservedMinimumTier: MembershipTier

    public init(
        id: SpreadId,
        cardCount: Int,
        difficulty: SpreadDifficulty,
        estimatedMinutes: Int,
        systemImage: String,
        name: LocalizedText,
        tagline: LocalizedText,
        description: LocalizedText,
        positions: [SpreadPosition],
        reservedMinimumTier: MembershipTier = .free
    ) {
        self.id = id
        self.cardCount = cardCount
        self.difficulty = difficulty
        self.estimatedMinutes = estimatedMinutes
        self.systemImage = systemImage
        self.name = name
        self.tagline = tagline
        self.description = description
        self.positions = positions
        self.reservedMinimumTier = reservedMinimumTier
    }
}

public struct DrawnCard: Codable, Sendable, Equatable, Identifiable {
    public let positionIndex: Int
    public let cardId: String
    public let orientation: CardOrientation
    public var isRevealed: Bool
    public let drawnAt: Date

    public var id: Int { positionIndex }

    public init(
        positionIndex: Int,
        cardId: String,
        orientation: CardOrientation,
        isRevealed: Bool = false,
        drawnAt: Date = Date()
    ) {
        self.positionIndex = positionIndex
        self.cardId = cardId
        self.orientation = orientation
        self.isRevealed = isRevealed
        self.drawnAt = drawnAt
    }
}

public enum DignityRelation: String, Codable, Sendable {
    case amplified
    case harmonious
    case tense
    case balanced

    public var localizedName: LocalizedText {
        switch self {
        case .amplified:
            return LocalizedText(zhCN: "元素共振 · 能量放大", zhTW: "元素共振 · 能量放大", en: "Amplified Resonance")
        case .harmonious:
            return LocalizedText(zhCN: "顺流调和 · 稳步推进", zhTW: "順流調和 · 穩步推進", en: "Harmonious Flow")
        case .tense:
            return LocalizedText(zhCN: "元素碰撞 · 破局转化", zhTW: "元素碰撞 · 破局轉化", en: "Creative Tension")
        case .balanced:
            return LocalizedText(zhCN: "多维平衡 · 从容觉察", zhTW: "多維平衡 · 從容覺察", en: "Balanced Equilibrium")
        }
    }
}

public struct YesNoVerdict: Codable, Sendable, Equatable {
    public let answer: YesNoPolarity
    public let confidence: Int // 50...98
    public let rationale: LocalizedText

    public init(answer: YesNoPolarity, confidence: Int, rationale: LocalizedText) {
        self.answer = answer
        self.confidence = confidence
        self.rationale = rationale
    }
}

/// Beginner-friendly reading depth selector so zero-experience users never need to memorize esoteric spread names.
public enum ReadingDepthMode: String, Codable, Sendable, CaseIterable, Identifiable {
    case quickOne = "quick-one"
    case storyThree = "story-three"
    case deepFive = "deep-five"

    public var id: String { rawValue }

    public var cardCountLabel: LocalizedText {
        switch self {
        case .quickOne:
            return LocalizedText(zhCN: "1张 · 直觉速答", zhTW: "1張 · 直覺速答", en: "1 Card · Direct")
        case .storyThree:
            return LocalizedText(zhCN: "3张 · 来龙去脉", zhTW: "3張 · 來龍去脈", en: "3 Cards · Full Story")
        case .deepFive:
            return LocalizedText(zhCN: "5张 · 深度剖析", zhTW: "5張 · 深度剖析", en: "5 Cards · Deep Dive")
        }
    }

    /// Concise larger-font pill label for the Sanctuary altar selector.
    public var compactSanctuaryLabel: LocalizedText {
        switch self {
        case .quickOne:
            return LocalizedText(zhCN: "1张 · 速答", zhTW: "1張 · 速答", en: "1 Card")
        case .storyThree:
            return LocalizedText(zhCN: "3张 · 脉络", zhTW: "3張 · 脈絡", en: "3 Cards")
        case .deepFive:
            return LocalizedText(zhCN: "5张 · 深剖", zhTW: "5張 · 深剖", en: "5 Cards")
        }
    }

    public var systemImage: String {
        switch self {
        case .quickOne: return "sparkle"
        case .storyThree: return "rectangle.split.3x1.fill"
        case .deepFive: return "sparkles.rectangle.stack.fill"
        }
    }
}

public enum QuestionAnswerTone: String, Codable, Sendable, Equatable {
    case favorable
    case conditional
    case cautious
    case optionA
    case optionB
    case balancedPaths

    public var systemImage: String {
        switch self {
        case .favorable: return "checkmark.seal.fill"
        case .conditional: return "compass.drawing"
        case .cautious: return "exclamationmark.shield.fill"
        case .optionA, .optionB, .balancedPaths: return "arrow.triangle.branch"
        }
    }
}

public struct TwoPathComparisonSummary: Codable, Sendable, Equatable {
    public let pathATitle: LocalizedText
    public let pathAScore: Int
    public let pathASummary: LocalizedText
    public let pathBTitle: LocalizedText
    public let pathBScore: Int
    public let pathBSummary: LocalizedText
    public let recommendation: LocalizedText

    public init(
        pathATitle: LocalizedText,
        pathAScore: Int,
        pathASummary: LocalizedText,
        pathBTitle: LocalizedText,
        pathBScore: Int,
        pathBSummary: LocalizedText,
        recommendation: LocalizedText
    ) {
        self.pathATitle = pathATitle
        self.pathAScore = pathAScore
        self.pathASummary = pathASummary
        self.pathBTitle = pathBTitle
        self.pathBScore = pathBScore
        self.pathBSummary = pathBSummary
        self.recommendation = recommendation
    }
}

public struct CardSlotPlainInsight: Codable, Sendable, Equatable, Identifiable {
    public let positionIndex: Int
    public let plainRoleTitle: LocalizedText
    public let directMeaning: LocalizedText
    public let practicalTip: LocalizedText

    public var id: Int { positionIndex }

    public init(
        positionIndex: Int,
        plainRoleTitle: LocalizedText,
        directMeaning: LocalizedText,
        practicalTip: LocalizedText
    ) {
        self.positionIndex = positionIndex
        self.plainRoleTitle = plainRoleTitle
        self.directMeaning = directMeaning
        self.practicalTip = practicalTip
    }
}

/// Tailored sub-question generated for a single card slot in a Question Group (`问题组`).
public struct GeneratedSlotPrompt: Codable, Sendable, Equatable, Identifiable {
    public let positionIndex: Int
    public let positionKey: String
    /// Short slot badge displayed in the bottom Question-Group dock (e.g., `"果断出手·过程"`).
    public let badgeLabel: LocalizedText
    /// Full plain-spoken sub-question anchored to the user's real question (e.g., `"选「果断出手推进」走起来顺不顺？"`).
    public let promptQuestion: LocalizedText
    /// Concise 1-line explanation of what this card reveals for the user's question.
    public let promptHint: LocalizedText

    public var id: Int { positionIndex }

    public init(
        positionIndex: Int,
        positionKey: String,
        badgeLabel: LocalizedText,
        promptQuestion: LocalizedText,
        promptHint: LocalizedText
    ) {
        self.positionIndex = positionIndex
        self.positionKey = positionKey
        self.badgeLabel = badgeLabel
        self.promptQuestion = promptQuestion
        self.promptHint = promptHint
    }
}

/// Structured decomposition of a user's natural-language question into tailored Question-Group sub-prompts.
/// Produced deterministically offline today and pluggable with future LLM generation via `TarotQuestionPromptGenerating`.
public struct QuestionPromptPlan: Codable, Sendable, Equatable {
    public let sourceQuestion: String
    public let topic: ReadingTopic
    public let spreadId: SpreadId
    public let focusSubject: LocalizedText
    public let choiceALabel: LocalizedText?
    public let choiceBLabel: LocalizedText?
    public let slotPrompts: [GeneratedSlotPrompt]
    public let isAIGenerated: Bool

    public init(
        sourceQuestion: String,
        topic: ReadingTopic,
        spreadId: SpreadId,
        focusSubject: LocalizedText,
        choiceALabel: LocalizedText? = nil,
        choiceBLabel: LocalizedText? = nil,
        slotPrompts: [GeneratedSlotPrompt],
        isAIGenerated: Bool = false
    ) {
        self.sourceQuestion = sourceQuestion
        self.topic = topic
        self.spreadId = spreadId
        self.focusSubject = focusSubject
        self.choiceALabel = choiceALabel
        self.choiceBLabel = choiceBLabel
        self.slotPrompts = slotPrompts
        self.isAIGenerated = isAIGenerated
    }

    public func slotPrompt(at positionIndex: Int) -> GeneratedSlotPrompt? {
        slotPrompts.first(where: { $0.positionIndex == positionIndex })
    }
}

/// Zero-jargon, question-anchored answer report built directly around what the user asked.
public struct QuestionReadingAnswer: Codable, Sendable, Equatable {
    public let displayQuestion: LocalizedText
    public let conclusionBadge: LocalizedText
    public let tone: QuestionAnswerTone
    public let confidencePercent: Int
    public let directAnswer: LocalizedText
    public let plainBreakdown: LocalizedText
    public let actionSteps: [LocalizedText]
    public let watchOut: LocalizedText
    public let timingHint: LocalizedText
    public let twoPathComparison: TwoPathComparisonSummary?
    public let slotInsights: [CardSlotPlainInsight]

    public init(
        displayQuestion: LocalizedText,
        conclusionBadge: LocalizedText,
        tone: QuestionAnswerTone,
        confidencePercent: Int,
        directAnswer: LocalizedText,
        plainBreakdown: LocalizedText,
        actionSteps: [LocalizedText],
        watchOut: LocalizedText,
        timingHint: LocalizedText,
        twoPathComparison: TwoPathComparisonSummary? = nil,
        slotInsights: [CardSlotPlainInsight] = []
    ) {
        self.displayQuestion = displayQuestion
        self.conclusionBadge = conclusionBadge
        self.tone = tone
        self.confidencePercent = confidencePercent
        self.directAnswer = directAnswer
        self.plainBreakdown = plainBreakdown
        self.actionSteps = actionSteps
        self.watchOut = watchOut
        self.timingHint = timingHint
        self.twoPathComparison = twoPathComparison
        self.slotInsights = slotInsights
    }
}

public struct SpreadSynthesis: Codable, Sendable, Equatable {
    public let dominantElement: TarotElement
    public let elementCounts: [String: Int]
    public let majorCount: Int
    public let reversedCount: Int
    public let energyScore: Int
    public let dignityRelation: DignityRelation
    public let yesNoVerdict: YesNoVerdict?
    public let headline: LocalizedText
    public let narrative: LocalizedText
    public let actionGuidance: LocalizedText
    /// Optional plain-language answer directly addressing the user's question (nil-safe for Build 7 saved records).
    public let questionAnswer: QuestionReadingAnswer?

    public init(
        dominantElement: TarotElement,
        elementCounts: [String: Int],
        majorCount: Int,
        reversedCount: Int,
        energyScore: Int,
        dignityRelation: DignityRelation,
        yesNoVerdict: YesNoVerdict? = nil,
        headline: LocalizedText,
        narrative: LocalizedText,
        actionGuidance: LocalizedText,
        questionAnswer: QuestionReadingAnswer? = nil
    ) {
        self.dominantElement = dominantElement
        self.elementCounts = elementCounts
        self.majorCount = majorCount
        self.reversedCount = reversedCount
        self.energyScore = energyScore
        self.dignityRelation = dignityRelation
        self.yesNoVerdict = yesNoVerdict
        self.headline = headline
        self.narrative = narrative
        self.actionGuidance = actionGuidance
        self.questionAnswer = questionAnswer
    }
}

public enum MoodTag: String, Codable, Sendable, CaseIterable, Identifiable {
    case calm
    case curious
    case hopeful
    case anxious
    case inspired

    public var id: String { rawValue }

    public var localizedName: LocalizedText {
        switch self {
        case .calm:
            return LocalizedText(zhCN: "平静", zhTW: "平靜", en: "Calm")
        case .curious:
            return LocalizedText(zhCN: "好奇", zhTW: "好奇", en: "Curious")
        case .hopeful:
            return LocalizedText(zhCN: "期许", zhTW: "期許", en: "Hopeful")
        case .anxious:
            return LocalizedText(zhCN: "迷茫", zhTW: "迷茫", en: "Reflective")
        case .inspired:
            return LocalizedText(zhCN: "顿悟", zhTW: "頓悟", en: "Inspired")
        }
    }

    public var emoji: String {
        switch self {
        case .calm: return "🌙"
        case .curious: return "🔮"
        case .hopeful: return "✨"
        case .anxious: return "🌊"
        case .inspired: return "🌟"
        }
    }
}

public struct ReadingRecord: Codable, Sendable, Equatable, Identifiable {
    public let id: String
    public let createdAt: Date
    public let spreadId: SpreadId
    public let topic: ReadingTopic
    public let question: String
    public let drawnCards: [DrawnCard]
    public let synthesis: SpreadSynthesis
    public var journalNote: String
    public var mood: MoodTag?
    /// Reserved correlation ID for future AI dialogue continuation; unused when AI flag is off.
    public var reservedAIThreadId: String?

    public init(
        id: String = UUID().uuidString,
        createdAt: Date = Date(),
        spreadId: SpreadId,
        topic: ReadingTopic,
        question: String,
        drawnCards: [DrawnCard],
        synthesis: SpreadSynthesis,
        journalNote: String = "",
        mood: MoodTag? = nil,
        reservedAIThreadId: String? = nil
    ) {
        self.id = id
        self.createdAt = createdAt
        self.spreadId = spreadId
        self.topic = topic
        self.question = question
        self.drawnCards = drawnCards
        self.synthesis = synthesis
        self.journalNote = journalNote
        self.mood = mood
        self.reservedAIThreadId = reservedAIThreadId
    }
}

public struct CardUnlockRecord: Codable, Sendable, Equatable {
    public let cardId: String
    public let firstDrawnAt: Date
    public var drawCount: Int
    public var uprightCount: Int
    public var reversedCount: Int

    public init(
        cardId: String,
        firstDrawnAt: Date = Date(),
        drawCount: Int = 1,
        uprightCount: Int = 0,
        reversedCount: Int = 0
    ) {
        self.cardId = cardId
        self.firstDrawnAt = firstDrawnAt
        self.drawCount = drawCount
        self.uprightCount = uprightCount
        self.reversedCount = reversedCount
    }
}

public struct CollectionSnapshot: Codable, Sendable, Equatable {
    public var unlockedByCardId: [String: CardUnlockRecord]
    public var dailyStreak: Int
    public var lastDailyDrawDayKey: String?

    public init(
        unlockedByCardId: [String: CardUnlockRecord] = [:],
        dailyStreak: Int = 0,
        lastDailyDrawDayKey: String? = nil
    ) {
        self.unlockedByCardId = unlockedByCardId
        self.dailyStreak = dailyStreak
        self.lastDailyDrawDayKey = lastDailyDrawDayKey
    }
}

public struct QuizProgressSnapshot: Codable, Sendable, Equatable {
    public var totalAnswered: Int
    public var totalCorrect: Int
    public var currentStreak: Int
    public var bestStreak: Int
    public var insightXP: Int

    public init(
        totalAnswered: Int = 0,
        totalCorrect: Int = 0,
        currentStreak: Int = 0,
        bestStreak: Int = 0,
        insightXP: Int = 0
    ) {
        self.totalAnswered = totalAnswered
        self.totalCorrect = totalCorrect
        self.currentStreak = currentStreak
        self.bestStreak = bestStreak
        self.insightXP = insightXP
    }
}

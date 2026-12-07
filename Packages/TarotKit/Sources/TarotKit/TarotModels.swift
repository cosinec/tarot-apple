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
        case .growth:
            return LocalizedText(zhCN: "内在成长", zhTW: "內在成長", en: "Growth")
        }
    }

    public var systemImage: String {
        switch self {
        case .general: return "sparkles"
        case .love: return "heart.fill"
        case .career: return "briefcase.fill"
        case .wealth: return "diamond.fill"
        case .growth: return "moon.stars.fill"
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
        actionGuidance: LocalizedText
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

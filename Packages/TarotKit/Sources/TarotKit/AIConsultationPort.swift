import Foundation

// MARK: - Dormant Pluggable AI Consultation Architecture
//
// Architectural Note:
// By default (`TarotFeatureFlags.enableAIChat == false`), `DormantNoOpAIService` is injected
// and ZERO UI elements are rendered (end-users have no awareness of AI features).
// When flipped on in a future release, this layer provides structured Tarot context prompt building,
// multi-turn follow-up threads, VIP custom reader personas, and streaming HTTP delivery.

public enum AIReaderPersona: Codable, Sendable, Equatable, Hashable {
    case jungian
    case healing
    case hermetic
    case bespoke(title: String, systemDirective: String)

    public var displayName: LocalizedText {
        switch self {
        case .jungian:
            return LocalizedText(zhCN: "荣格心理派", zhTW: "榮格心理派", en: "Jungian Archetypal")
        case .healing:
            return LocalizedText(zhCN: "星月疗愈派", zhTW: "星月療癒派", en: "Celestial Healing")
        case .hermetic:
            return LocalizedText(zhCN: "古典直断派", zhTW: "古典直斷派", en: "Classical Hermetic")
        case .bespoke(let title, _):
            return LocalizedText(zhCN: title, zhTW: title, en: title)
        }
    }
}

public struct AIConsultationMessage: Codable, Sendable, Equatable, Identifiable {
    public enum Role: String, Codable, Sendable {
        case system
        case user
        case assistant
    }

    public let id: String
    public let role: Role
    public let content: String
    public let createdAt: Date

    public init(
        id: String = UUID().uuidString,
        role: Role,
        content: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.createdAt = createdAt
    }
}

public struct AIConsultationCardContext: Codable, Sendable, Equatable {
    public let positionTitle: String
    public let cardName: String
    public let orientation: CardOrientation
    public let element: TarotElement
    public let coreMeaning: String

    public init(
        positionTitle: String,
        cardName: String,
        orientation: CardOrientation,
        element: TarotElement,
        coreMeaning: String
    ) {
        self.positionTitle = positionTitle
        self.cardName = cardName
        self.orientation = orientation
        self.element = element
        self.coreMeaning = coreMeaning
    }
}

public struct AIConsultationRequest: Codable, Sendable, Equatable {
    public let readingId: String
    public let spreadName: String
    public let topic: ReadingTopic
    public let userQuestion: String
    public let locale: TarotLocale
    public let persona: AIReaderPersona
    public let cards: [AIConsultationCardContext]
    public let synthesisSummary: String
    public let history: [AIConsultationMessage]
    public let followUpPrompt: String

    public init(
        readingId: String,
        spreadName: String,
        topic: ReadingTopic,
        userQuestion: String,
        locale: TarotLocale,
        persona: AIReaderPersona = .jungian,
        cards: [AIConsultationCardContext],
        synthesisSummary: String,
        history: [AIConsultationMessage] = [],
        followUpPrompt: String
    ) {
        self.readingId = readingId
        self.spreadName = spreadName
        self.topic = topic
        self.userQuestion = userQuestion
        self.locale = locale
        self.persona = persona
        self.cards = cards
        self.synthesisSummary = synthesisSummary
        self.history = history
        self.followUpPrompt = followUpPrompt
    }
}

public struct AIConsultationChunk: Sendable, Equatable {
    public let delta: String
    public let isFinal: Bool

    public init(delta: String, isFinal: Bool = false) {
        self.delta = delta
        self.isFinal = isFinal
    }
}

public enum TarotAIServiceError: Error, Sendable, Equatable {
    case featureDisabled
    case entitlementRequired(MembershipTier)
    case endpointNotConfigured
    case transportFailure(String)
}

public protocol TarotAIConsultationService: Sendable {
    var isAvailable: Bool { get }
    func streamConsultation(
        _ request: AIConsultationRequest
    ) -> AsyncThrowingStream<AIConsultationChunk, any Error>
}

/// Default silent service active while AI dialogue is hidden from end-users.
public struct DormantNoOpAIService: TarotAIConsultationService {
    public var isAvailable: Bool { false }

    public init() {}

    public func streamConsultation(
        _ request: AIConsultationRequest
    ) -> AsyncThrowingStream<AIConsultationChunk, any Error> {
        AsyncThrowingStream { continuation in
            continuation.finish(throwing: TarotAIServiceError.featureDisabled)
        }
    }
}

// MARK: - Dormant Pluggable AI Question-Group Decomposition Port

/// Request payload for decomposing a user's question into tailored per-slot Question-Group sub-prompts (`QuestionPromptPlan`).
public struct QuestionPromptGenerationRequest: Codable, Sendable, Equatable {
    public let userQuestion: String
    public let topic: ReadingTopic
    public let spreadId: SpreadId
    public let positionKeys: [String]
    public let locale: TarotLocale
    public let fallbackPlan: QuestionPromptPlan

    public init(
        userQuestion: String,
        topic: ReadingTopic,
        spreadId: SpreadId,
        positionKeys: [String],
        locale: TarotLocale,
        fallbackPlan: QuestionPromptPlan
    ) {
        self.userQuestion = userQuestion
        self.topic = topic
        self.spreadId = spreadId
        self.positionKeys = positionKeys
        self.locale = locale
        self.fallbackPlan = fallbackPlan
    }
}

/// Pluggable port allowing a future LLM backend to dynamically generate Question-Group sub-prompts
/// while seamlessly falling back to `QuestionDivinationAdvisor.buildQuestionPromptPlan` when `enableAIChat == false`.
public protocol TarotQuestionPromptGenerating: Sendable {
    var isAvailable: Bool { get }
    func generatePromptPlan(
        _ request: QuestionPromptGenerationRequest
    ) async throws -> QuestionPromptPlan
}

/// Default silent question-prompt generator while AI features are dormant.
public struct DormantNoOpQuestionPromptService: TarotQuestionPromptGenerating {
    public var isAvailable: Bool { false }

    public init() {}

    public func generatePromptPlan(
        _ request: QuestionPromptGenerationRequest
    ) async throws -> QuestionPromptPlan {
        throw TarotAIServiceError.featureDisabled
    }
}

/// Builds deterministic, locale-aware Tarot system & context prompts for future LLM integration.
public enum TarotAIPromptBuilder {
    public static func buildQuestionDecompositionMessages(
        for request: QuestionPromptGenerationRequest
    ) -> [AIConsultationMessage] {
        let languageRule: String
        switch request.locale {
        case .zhCN:
            languageRule = "输出贴近日常口语的简体中文子问题，严禁把用户真实选项机械替换成「方案 A / 方案 B」。"
        case .zhTW:
            languageRule = "輸出貼近日常口語的繁體中文子問題，嚴禁把用戶真實選項機械替換成「方案 A / 方案 B」。"
        case .en:
            languageRule = "Output concise, plain-spoken English sub-questions; never replace the user's real options with generic 'Option A / Option B'."
        }

        let slotsList = request.positionKeys.enumerated().map { idx, key in
            "\(idx + 1). slot_index=\(idx), position_key=\(key)"
        }.joined(separator: "\n")

        let systemPrompt = """
        You are Aether Tarot's Question-Group Decomposition Engine.
        Break the user's real-life question into \(request.positionKeys.count) specific card-draw sub-prompts matching each slot's role.
        \(languageRule)
        Return JSON matching QuestionPromptPlan (focusSubject, choiceALabel, choiceBLabel, slotPrompts[badgeLabel, promptQuestion, promptHint]).
        """

        let userPrompt = """
        Topic: \(request.topic.rawValue)
        Spread: \(request.spreadId.rawValue)
        User Question: \(request.userQuestion.isEmpty ? "(General topic guidance)" : request.userQuestion)
        Slots:
        \(slotsList)
        """

        return [
            AIConsultationMessage(role: .system, content: systemPrompt),
            AIConsultationMessage(role: .user, content: userPrompt),
        ]
    }

    public static func buildMessages(for request: AIConsultationRequest) -> [AIConsultationMessage] {
        let languageDirective: String
        switch request.locale {
        case .zhCN:
            languageDirective = "请严格使用自然、温暖且富有洞察力的简体中文回答。"
        case .zhTW:
            languageDirective = "請嚴格使用自然、溫暖且富有洞察力的繁體中文回答。"
        case .en:
            languageDirective = "Respond strictly in natural, insightful, and empathetic English."
        }

        let personaDirective: String
        switch request.persona {
        case .jungian:
            personaDirective = "Adopt a Jungian archetypal lens focusing on individuation, subconscious projection, and actionable agency."
        case .healing:
            personaDirective = "Adopt a gentle, compassionate, restorative tone emphasizing emotional clarity and self-care."
        case .hermetic:
            personaDirective = "Adopt a classical symbolic Tarot lens weaving elemental dignities, numerology, and astrological correspondences."
        case .bespoke(_, let customDirective):
            personaDirective = customDirective
        }

        let cardLines = request.cards.enumerated().map { idx, item in
            "\(idx + 1). [\(item.positionTitle)] \(item.cardName) (\(item.orientation.rawValue), \(item.element.rawValue)) — \(item.coreMeaning)"
        }.joined(separator: "\n")

        let systemText = """
        You are Aether Tarot's expert Tarot mentor.
        \(personaDirective)
        \(languageDirective)

        Spread: \(request.spreadName)
        Topic: \(request.topic.rawValue)
        Original Question: \(request.userQuestion.isEmpty ? "(Open guidance)" : request.userQuestion)
        Drawn Cards:
        \(cardLines)

        Elemental Synthesis:
        \(request.synthesisSummary)
        """

        var messages = [AIConsultationMessage(role: .system, content: systemText)]
        messages.append(contentsOf: request.history)
        messages.append(AIConsultationMessage(role: .user, content: request.followUpPrompt))
        return messages
    }
}

import Foundation

// MARK: - Dormant Membership & Bespoke Customization Architecture
//
// Architectural Note:
// When `isMembershipSystemEnabled == false` (current shipping default),
// `isMembershipUIVisible` is `false` so zero VIP badges, paywalls, or locked states
// appear anywhere in the app. When enabled in a future release, tier gates and
// custom VIP personalization profiles activate cleanly without UI restructuring.

public enum MembershipTier: Int, Codable, Sendable, CaseIterable, Comparable {
    case free = 0
    case starlightPlus = 1
    case aetherBespoke = 2

    public static func < (lhs: MembershipTier, rhs: MembershipTier) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    public var localizedName: LocalizedText {
        switch self {
        case .free:
            return LocalizedText(zhCN: "星尘旅人", zhTW: "星塵旅人", en: "Stardust Explorer")
        case .starlightPlus:
            return LocalizedText(zhCN: "星辉会员", zhTW: "星輝會員", en: "Starlight Plus")
        case .aetherBespoke:
            return LocalizedText(zhCN: "以太高定会员", zhTW: "以太高定會員", en: "Aether Bespoke")
        }
    }
}

public enum TarotCapability: String, Codable, Sendable, CaseIterable {
    case aiFollowUpChat
    case bespokeReaderPersona
    case customCrystalDeckTheme
    case customSpreadBuilder
    case deepYearlyForecast
    case unlimitedCelticCross
}

public enum CrystalDeckShaderPreset: String, Codable, Sendable, CaseIterable {
    case obsidianGold
    case amethystNebula
    case lunarPearl
    case roseAlchemy
}

/// User-tailored customization profile reserved for the future Membership Customization tier.
public struct BespokeCustomizationProfile: Codable, Sendable, Equatable {
    public var customPersonaTitle: String
    public var customPersonaDirective: String
    public var deckShaderPreset: CrystalDeckShaderPreset
    public var preferredFocusTopics: [ReadingTopic]
    public var personalMantra: String

    public init(
        customPersonaTitle: String = "",
        customPersonaDirective: String = "",
        deckShaderPreset: CrystalDeckShaderPreset = .obsidianGold,
        preferredFocusTopics: [ReadingTopic] = [.general],
        personalMantra: String = ""
    ) {
        self.customPersonaTitle = customPersonaTitle
        self.customPersonaDirective = customPersonaDirective
        self.deckShaderPreset = deckShaderPreset
        self.preferredFocusTopics = preferredFocusTopics
        self.personalMantra = personalMantra
    }
}

public enum EntitlementDecision: Sendable, Equatable {
    case allowed
    case hidden
    case requiresUpgrade(minimumTier: MembershipTier)

    public var isAllowed: Bool {
        if case .allowed = self { return true }
        return false
    }
}

public protocol EntitlementEvaluating: Sendable {
    var isMembershipUIVisible: Bool { get }
    var currentTier: MembershipTier { get }
    func evaluate(_ capability: TarotCapability) -> EntitlementDecision
}

public struct DefaultEntitlementService: EntitlementEvaluating {
    public let isMembershipSystemEnabled: Bool
    public let isAIChatEnabled: Bool
    public let currentTier: MembershipTier

    public var isMembershipUIVisible: Bool {
        isMembershipSystemEnabled
    }

    public init(
        isMembershipSystemEnabled: Bool = false,
        isAIChatEnabled: Bool = false,
        currentTier: MembershipTier = .free
    ) {
        self.isMembershipSystemEnabled = isMembershipSystemEnabled
        self.isAIChatEnabled = isAIChatEnabled
        self.currentTier = currentTier
    }

    public func evaluate(_ capability: TarotCapability) -> EntitlementDecision {
        switch capability {
        case .aiFollowUpChat:
            guard isAIChatEnabled else { return .hidden }
            guard isMembershipSystemEnabled else { return .allowed }
            return currentTier >= .starlightPlus ? .allowed : .requiresUpgrade(minimumTier: .starlightPlus)

        case .bespokeReaderPersona:
            guard isAIChatEnabled && isMembershipSystemEnabled else { return .hidden }
            return currentTier >= .aetherBespoke ? .allowed : .requiresUpgrade(minimumTier: .aetherBespoke)

        case .customCrystalDeckTheme, .customSpreadBuilder, .deepYearlyForecast:
            guard isMembershipSystemEnabled else { return .hidden }
            return currentTier >= .aetherBespoke ? .allowed : .requiresUpgrade(minimumTier: .aetherBespoke)

        case .unlimitedCelticCross:
            // Core spreads are completely open while membership UI is disabled
            guard isMembershipSystemEnabled else { return .allowed }
            return currentTier >= .starlightPlus ? .allowed : .requiresUpgrade(minimumTier: .starlightPlus)
        }
    }
}

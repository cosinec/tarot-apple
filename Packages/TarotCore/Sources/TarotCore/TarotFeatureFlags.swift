import Foundation
import TarotKit

/// Runtime feature toggles.
/// IMPORTANT: `enableAIChat` and `enableMembership` MUST default to `false` so end-users
/// experience zero awareness (no disabled buttons, no "coming soon" badges, no paywalls)
/// until those product phases are officially switched on.
public struct TarotFeatureFlags: Codable, Sendable, Equatable {
    public var enableAIChat: Bool
    public var enableMembership: Bool
    public var enableICloudSync: Bool
    /// Phone-number OTP sign-in. Off until a real SMS gateway is wired up: the serverless Beta mode shows the
    /// code on screen, which App Review rejects. Sign in with Apple and guest mode stay available.
    public var enablePhoneLogin: Bool

    /// Launch argument that turns phone sign-in on (UI tests exercise the Beta OTP flow with it).
    public static let enablePhoneLoginLaunchArgument = "--enable-phone-login"

    public init(
        enableAIChat: Bool = false,
        enableMembership: Bool = false,
        enableICloudSync: Bool = false,
        enablePhoneLogin: Bool = false
    ) {
        self.enableAIChat = enableAIChat
        self.enableMembership = enableMembership
        self.enableICloudSync = enableICloudSync
        self.enablePhoneLogin = enablePhoneLogin
    }

    private enum CodingKeys: String, CodingKey {
        case enableAIChat, enableMembership, enableICloudSync, enablePhoneLogin
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.enableAIChat = try container.decodeIfPresent(Bool.self, forKey: .enableAIChat) ?? false
        self.enableMembership = try container.decodeIfPresent(Bool.self, forKey: .enableMembership) ?? false
        self.enableICloudSync = try container.decodeIfPresent(Bool.self, forKey: .enableICloudSync) ?? false
        self.enablePhoneLogin = try container.decodeIfPresent(Bool.self, forKey: .enablePhoneLogin) ?? false
    }

    public static let `default` = TarotFeatureFlags(
        enableAIChat: false,
        enableMembership: false,
        enableICloudSync: false,
        enablePhoneLogin: false
    )

    public static func fromBundle(
        _ bundle: Bundle = .main,
        arguments: [String] = ProcessInfo.processInfo.arguments
    ) -> TarotFeatureFlags {
        let info = bundle.infoDictionary ?? [:]
        let aiEnabled = parsePlistBool(info["TarotAIChatEnabled"]) ?? false
        let membershipEnabled = parsePlistBool(info["TarotMembershipEnabled"]) ?? false
        let icloudEnabled = parsePlistBool(info["TarotICloudKVSEnabled"]) ?? false
        return TarotFeatureFlags(
            enableAIChat: aiEnabled,
            enableMembership: membershipEnabled,
            enableICloudSync: icloudEnabled,
            enablePhoneLogin: arguments.contains(enablePhoneLoginLaunchArgument)
        )
    }

    private static func parsePlistBool(_ raw: Any?) -> Bool? {
        if let boolVal = raw as? Bool {
            return boolVal
        }
        if let strVal = (raw as? String)?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() {
            if strVal == "YES" || strVal == "TRUE" || strVal == "1" { return true }
            if strVal == "NO" || strVal == "FALSE" || strVal == "0" { return false }
        }
        return nil
    }
}

public enum CelestialThemePreset: String, Codable, Sendable, CaseIterable, Identifiable {
    case aetherAbyss
    case nebulaAmethyst
    case lunarObsidian
    case studioSlate

    public var id: String { rawValue }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = (try? container.decode(String.self)) ?? Self.aetherAbyss.rawValue
        self = Self(rawValue: raw) ?? .aetherAbyss
    }

    public var localizedName: LocalizedText {
        switch self {
        case .aetherAbyss:
            return LocalizedText(zhCN: "星海深渊", zhTW: "星海深淵", en: "Aether Abyss")
        case .nebulaAmethyst:
            return LocalizedText(zhCN: "紫晶星云", zhTW: "紫晶星雲", en: "Nebula Amethyst")
        case .lunarObsidian:
            return LocalizedText(zhCN: "月曜黑金", zhTW: "月曜黑金", en: "Lunar Obsidian")
        case .studioSlate:
            return LocalizedText(zhCN: "极简雾曜", zhTW: "極簡霧曜", en: "Studio Slate")
        }
    }
}

public enum TarotFontScale: String, Codable, Sendable, CaseIterable, Identifiable {
    case compact
    case standard
    case large
    case extraLarge

    public var id: String { rawValue }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = (try? container.decode(String.self)) ?? Self.standard.rawValue
        self = Self(rawValue: raw) ?? .standard
    }

    /// Primary content & reading scale multiplier.
    public var scaleFactor: Double {
        switch self {
        case .compact:
            return 0.92
        case .standard:
            return 1.00
        case .large:
            return 1.10
        case .extraLarge:
            return 1.20
        }
    }

    /// Dampened scale multiplier for constrained horizontal chrome (buttons, tab labels, compact badges)
    /// so controls scale noticeably without overflowing narrow phone widths.
    public var chromeScaleFactor: Double {
        switch self {
        case .compact:
            return 0.94
        case .standard:
            return 1.00
        case .large:
            return 1.07
        case .extraLarge:
            return 1.14
        }
    }

    public var localizedName: LocalizedText {
        switch self {
        case .compact:
            return LocalizedText(zhCN: "紧凑", zhTW: "緊湊", en: "Compact")
        case .standard:
            return LocalizedText(zhCN: "标准", zhTW: "標準", en: "Standard")
        case .large:
            return LocalizedText(zhCN: "大字", zhTW: "大字", en: "Large")
        case .extraLarge:
            return LocalizedText(zhCN: "特大", zhTW: "特大", en: "Extra Large")
        }
    }
}

/// Selectable Tarot deck traditions & procedural card visual editions.
/// All 4 editions share the full 78-card Major & Minor Arcana structure while offering distinct card-back and card-front aesthetics.
public enum TarotDeckEdition: String, Codable, Sendable, CaseIterable, Identifiable {
    case classicWaite
    case marseilleCathedral
    case thothAlchemy
    case lunarMinimal

    public var id: String { rawValue }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = (try? container.decode(String.self)) ?? Self.classicWaite.rawValue
        self = Self(rawValue: raw) ?? .classicWaite
    }

    public var systemImage: String {
        switch self {
        case .classicWaite:
            return "sparkles"
        case .marseilleCathedral:
            return "crown.fill"
        case .thothAlchemy:
            return "hexagon.fill"
        case .lunarMinimal:
            return "moon.stars.fill"
        }
    }

    public var shortName: LocalizedText {
        switch self {
        case .classicWaite:
            return LocalizedText(zhCN: "经典韦特", zhTW: "經典韋特", en: "Waite Gold")
        case .marseilleCathedral:
            return LocalizedText(zhCN: "古典马赛", zhTW: "古典馬賽", en: "Marseille")
        case .thothAlchemy:
            return LocalizedText(zhCN: "托特炼金", zhTW: "托特煉金", en: "Thoth Prism")
        case .lunarMinimal:
            return LocalizedText(zhCN: "月影极简", zhTW: "月影極簡", en: "Lunar Minimal")
        }
    }

    public var localizedName: LocalizedText {
        switch self {
        case .classicWaite:
            return LocalizedText(zhCN: "经典韦特", zhTW: "經典韋特", en: "Rider-Waite")
        case .marseilleCathedral:
            return LocalizedText(zhCN: "古典马赛", zhTW: "古典馬賽", en: "Marseille")
        case .thothAlchemy:
            return LocalizedText(zhCN: "托特", zhTW: "托特", en: "Thoth")
        case .lunarMinimal:
            return LocalizedText(zhCN: "极简", zhTW: "極簡", en: "Minimal")
        }
    }

    public var traditionBadge: LocalizedText {
        switch self {
        case .classicWaite:
            return LocalizedText(zhCN: "最常见", zhTW: "最常見", en: "Most common")
        case .marseilleCathedral:
            return LocalizedText(zhCN: "古典风格", zhTW: "古典風格", en: "Classic")
        case .thothAlchemy:
            return LocalizedText(zhCN: "色彩鲜明", zhTW: "色彩鮮明", en: "Bold colors")
        case .lunarMinimal:
            return LocalizedText(zhCN: "简洁", zhTW: "簡潔", en: "Simple")
        }
    }

    public var plainSummary: LocalizedText {
        switch self {
        case .classicWaite:
            return LocalizedText(
                zhCN: "最常见的塔罗牌风格，图案好认，适合新手。",
                zhTW: "最常見的塔羅牌風格，圖案好認，適合新手。",
                en: "The most common tarot style. Easy to recognize, good for beginners."
            )
        case .marseilleCathedral:
            return LocalizedText(
                zhCN: "欧洲老式塔罗的风格，线条对称，比较庄重。",
                zhTW: "歐洲老式塔羅的風格，線條對稱，比較莊重。",
                en: "An old European style with symmetrical lines."
            )
        case .thothAlchemy:
            return LocalizedText(
                zhCN: "几何图形和占星符号多，颜色鲜明。",
                zhTW: "幾何圖形和占星符號多，顏色鮮明。",
                en: "Lots of geometry and astrology symbols, with bold colors."
            )
        case .lunarMinimal:
            return LocalizedText(
                zhCN: "现代简洁风格，装饰少，看起来清爽。",
                zhTW: "現代簡潔風格，裝飾少，看起來清爽。",
                en: "A modern, simple style with little decoration."
            )
        }
    }
}

public struct TarotUserPreferences: Codable, Sendable, Equatable {
    public var locale: TarotLocale
    public var themePreset: CelestialThemePreset
    public var deckEdition: TarotDeckEdition
    public var fontScale: TarotFontScale
    public var allowReversals: Bool
    public var enableHaptics: Bool
    public var autoRevealSynthesis: Bool
    public var savedBirthDate: Date?
    /// Reserved customization profile for future Membership tier; persisted invisibly.
    public var bespokeProfile: BespokeCustomizationProfile

    private enum CodingKeys: String, CodingKey {
        case locale
        case themePreset
        case deckEdition
        case fontScale
        case allowReversals
        case enableHaptics
        case autoRevealSynthesis
        case savedBirthDate
        case bespokeProfile
    }

    public init(
        locale: TarotLocale = TarotLocale.detectSystemDefault(),
        themePreset: CelestialThemePreset = .aetherAbyss,
        deckEdition: TarotDeckEdition = .classicWaite,
        fontScale: TarotFontScale = .standard,
        allowReversals: Bool = true,
        enableHaptics: Bool = true,
        autoRevealSynthesis: Bool = true,
        savedBirthDate: Date? = nil,
        bespokeProfile: BespokeCustomizationProfile = BespokeCustomizationProfile()
    ) {
        self.locale = locale
        self.themePreset = themePreset
        self.deckEdition = deckEdition
        self.fontScale = fontScale
        self.allowReversals = allowReversals
        self.enableHaptics = enableHaptics
        self.autoRevealSynthesis = autoRevealSynthesis
        self.savedBirthDate = savedBirthDate
        self.bespokeProfile = bespokeProfile
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.locale = (try? container.decodeIfPresent(TarotLocale.self, forKey: .locale)) ?? TarotLocale.detectSystemDefault()
        self.themePreset = (try? container.decodeIfPresent(CelestialThemePreset.self, forKey: .themePreset)) ?? .aetherAbyss
        self.deckEdition = (try? container.decodeIfPresent(TarotDeckEdition.self, forKey: .deckEdition)) ?? .classicWaite
        self.fontScale = (try? container.decodeIfPresent(TarotFontScale.self, forKey: .fontScale)) ?? .standard
        self.allowReversals = (try? container.decodeIfPresent(Bool.self, forKey: .allowReversals)) ?? true
        self.enableHaptics = (try? container.decodeIfPresent(Bool.self, forKey: .enableHaptics)) ?? true
        self.autoRevealSynthesis = (try? container.decodeIfPresent(Bool.self, forKey: .autoRevealSynthesis)) ?? true
        self.savedBirthDate = try? container.decodeIfPresent(Date.self, forKey: .savedBirthDate)
        self.bespokeProfile = (try? container.decodeIfPresent(BespokeCustomizationProfile.self, forKey: .bespokeProfile)) ?? BespokeCustomizationProfile()
    }
}

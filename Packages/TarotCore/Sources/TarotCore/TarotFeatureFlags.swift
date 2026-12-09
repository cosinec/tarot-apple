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

    public init(
        enableAIChat: Bool = false,
        enableMembership: Bool = false,
        enableICloudSync: Bool = false
    ) {
        self.enableAIChat = enableAIChat
        self.enableMembership = enableMembership
        self.enableICloudSync = enableICloudSync
    }

    public static let `default` = TarotFeatureFlags(
        enableAIChat: false,
        enableMembership: false,
        enableICloudSync: false
    )

    public static func fromBundle(_ bundle: Bundle = .main) -> TarotFeatureFlags {
        let info = bundle.infoDictionary ?? [:]
        let aiEnabled = parsePlistBool(info["TarotAIChatEnabled"]) ?? false
        let membershipEnabled = parsePlistBool(info["TarotMembershipEnabled"]) ?? false
        let icloudEnabled = parsePlistBool(info["TarotICloudKVSEnabled"]) ?? false
        return TarotFeatureFlags(
            enableAIChat: aiEnabled,
            enableMembership: membershipEnabled,
            enableICloudSync: icloudEnabled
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

public struct TarotUserPreferences: Codable, Sendable, Equatable {
    public var locale: TarotLocale
    public var themePreset: CelestialThemePreset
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
        fontScale: TarotFontScale = .standard,
        allowReversals: Bool = true,
        enableHaptics: Bool = true,
        autoRevealSynthesis: Bool = true,
        savedBirthDate: Date? = nil,
        bespokeProfile: BespokeCustomizationProfile = BespokeCustomizationProfile()
    ) {
        self.locale = locale
        self.themePreset = themePreset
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
        self.fontScale = (try? container.decodeIfPresent(TarotFontScale.self, forKey: .fontScale)) ?? .standard
        self.allowReversals = (try? container.decodeIfPresent(Bool.self, forKey: .allowReversals)) ?? true
        self.enableHaptics = (try? container.decodeIfPresent(Bool.self, forKey: .enableHaptics)) ?? true
        self.autoRevealSynthesis = (try? container.decodeIfPresent(Bool.self, forKey: .autoRevealSynthesis)) ?? true
        self.savedBirthDate = try? container.decodeIfPresent(Date.self, forKey: .savedBirthDate)
        self.bespokeProfile = (try? container.decodeIfPresent(BespokeCustomizationProfile.self, forKey: .bespokeProfile)) ?? BespokeCustomizationProfile()
    }
}

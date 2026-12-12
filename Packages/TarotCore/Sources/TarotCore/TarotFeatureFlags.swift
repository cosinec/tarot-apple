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
            return LocalizedText(zhCN: "经典韦特 · 星耀鎏金", zhTW: "經典韋特 · 星耀鎏金", en: "Rider-Waite · Astral Gold")
        case .marseilleCathedral:
            return LocalizedText(zhCN: "古典马赛 · 圣堂彩窗", zhTW: "古典馬賽 · 聖堂彩窗", en: "Marseille · Stained Glass")
        case .thothAlchemy:
            return LocalizedText(zhCN: "托特秘仪 · 棱镜炼金", zhTW: "托特秘儀 · 稜鏡煉金", en: "Thoth · Esoteric Prism")
        case .lunarMinimal:
            return LocalizedText(zhCN: "月影流光 · 极简银辉", zhTW: "月影流光 · 極簡銀輝", en: "Lunar Silk · Minimal Silver")
        }
    }

    public var traditionBadge: LocalizedText {
        switch self {
        case .classicWaite:
            return LocalizedText(zhCN: "最通用好懂", zhTW: "最通用好懂", en: "Most Intuitive")
        case .marseilleCathedral:
            return LocalizedText(zhCN: "欧洲古典纹章", zhTW: "歐洲古典紋章", en: "Classic Heraldic")
        case .thothAlchemy:
            return LocalizedText(zhCN: "深层心理剖析", zhTW: "深層心理剖析", en: "Deep Psychological")
        case .lunarMinimal:
            return LocalizedText(zhCN: "现代清爽极简", zhTW: "現代清爽極簡", en: "Clean Minimalist")
        }
    }

    public var plainSummary: LocalizedText {
        switch self {
        case .classicWaite:
            return LocalizedText(
                zhCN: "全球最通用的入门牌组，暖金星盘配故事感符号，新手看一眼就能懂。",
                zhTW: "全球最通用的入門牌組，暖金星盤配故事感符號，新手看一眼就能懂。",
                en: "The world's most approachable deck tradition—warm astral gold with clear visual storytelling."
            )
        case .marseilleCathedral:
            return LocalizedText(
                zhCN: "源自欧洲古典彩绘花窗与纹章线条，庄重对称，适合做干脆直接的判断。",
                zhTW: "源自歐洲古典彩繪花窗與紋章線條，莊重對稱，適合做乾脆直接的判斷。",
                en: "Inspired by European stained-glass arches and heraldry—bold, symmetrical, and decisive."
            )
        case .thothAlchemy:
            return LocalizedText(
                zhCN: "融合占星与几何棱镜符号，锋利透彻，适合拆解复杂关系和内心纠结。",
                zhTW: "融合占星與幾何稜鏡符號，鋒利透徹，適合拆解複雜關係和內心糾結。",
                en: "Blends sacred hexagrams and prism geometry—sharp and revealing for complex dilemmas."
            )
        case .lunarMinimal:
            return LocalizedText(
                zhCN: "去掉繁复装饰的现代极简银线卡面，清爽安静，适合日常轻占卜与静心。",
                zhTW: "去掉繁複裝飾的現代極簡銀線卡面，清爽安靜，適合日常輕占卜與靜心。",
                en: "Strips away heavy ornament into serene silver-silk moon phases for calm daily readings."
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

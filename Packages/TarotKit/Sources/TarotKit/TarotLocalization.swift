import Foundation

/// Supported UI and Tarot Deck languages: Simplified Chinese, Traditional Chinese, and English.
public enum TarotLocale: String, CaseIterable, Codable, Sendable, Identifiable {
    case zhCN = "zh-CN"
    case zhTW = "zh-TW"
    case en = "en"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .zhCN: return "简体中文"
        case .zhTW: return "繁體中文"
        case .en: return "English"
        }
    }

    public var shortBadge: String {
        switch self {
        case .zhCN: return "简"
        case .zhTW: return "繁"
        case .en: return "EN"
        }
    }

    public static func detectSystemDefault(preferredLanguages: [String] = Locale.preferredLanguages) -> TarotLocale {
        guard let first = preferredLanguages.first?.lowercased() else {
            return .zhCN
        }
        if first.contains("hant") || first.contains("zh-tw") || first.contains("zh-hk") || first.contains("zh-mo") {
            return .zhTW
        }
        if first.hasPrefix("zh") {
            return .zhCN
        }
        return .en
    }
}

/// Trilingual localized string value object.
public struct LocalizedText: Codable, Sendable, Equatable, Hashable {
    public let zhCN: String
    public let zhTW: String
    public let en: String

    public init(zhCN: String, zhTW: String, en: String) {
        self.zhCN = zhCN
        self.zhTW = zhTW
        self.en = en
    }

    public func resolve(_ locale: TarotLocale) -> String {
        switch locale {
        case .zhCN: return zhCN
        case .zhTW: return zhTW
        case .en: return en
        }
    }
}

/// Trilingual localized array of keywords or bullet points.
public struct LocalizedList: Codable, Sendable, Equatable, Hashable {
    public let zhCN: [String]
    public let zhTW: [String]
    public let en: [String]

    public init(zhCN: [String], zhTW: [String], en: [String]) {
        self.zhCN = zhCN
        self.zhTW = zhTW
        self.en = en
    }

    public func resolve(_ locale: TarotLocale) -> [String] {
        switch locale {
        case .zhCN: return zhCN
        case .zhTW: return zhTW
        case .en: return en
        }
    }
}

import Foundation

// MARK: - Tarot Authentication & Account Domain Port (Sign in with Apple + Phone OTP)

public enum TarotAuthProviderKind: String, Codable, Sendable, CaseIterable, Equatable {
    case apple
    case phone

    public var systemImage: String {
        switch self {
        case .apple:
            return "apple.logo"
        case .phone:
            return "iphone.gen3"
        }
    }

    public var localizedName: LocalizedText {
        switch self {
        case .apple:
            return LocalizedText(
                zhCN: "Apple 账号",
                zhTW: "Apple 帳號",
                en: "Apple Account"
            )
        case .phone:
            return LocalizedText(
                zhCN: "手机号账号",
                zhTW: "手機號帳號",
                en: "Phone Account"
            )
        }
    }
}

public enum PhoneCountryDialCode: String, Codable, Sendable, CaseIterable, Identifiable, Equatable {
    case cnMainland = "+86"
    case hongKong = "+852"
    case macau = "+853"
    case taiwan = "+886"
    case usCanada = "+1"
    case singapore = "+65"
    case japan = "+81"
    case uk = "+44"

    public var id: String { rawValue }
    public var dialPrefix: String { rawValue }

    public var localizedLabel: LocalizedText {
        switch self {
        case .cnMainland:
            return LocalizedText(zhCN: "中国大陆 +86", zhTW: "中國大陸 +86", en: "China Mainland +86")
        case .hongKong:
            return LocalizedText(zhCN: "中国香港 +852", zhTW: "中國香港 +852", en: "Hong Kong +852")
        case .macau:
            return LocalizedText(zhCN: "中国澳门 +853", zhTW: "中國澳門 +853", en: "Macau +853")
        case .taiwan:
            return LocalizedText(zhCN: "中国台湾 +886", zhTW: "中國台灣 +886", en: "Taiwan +886")
        case .usCanada:
            return LocalizedText(zhCN: "美国/加拿大 +1", zhTW: "美國/加拿大 +1", en: "US / Canada +1")
        case .singapore:
            return LocalizedText(zhCN: "新加坡 +65", zhTW: "新加坡 +65", en: "Singapore +65")
        case .japan:
            return LocalizedText(zhCN: "日本 +81", zhTW: "日本 +81", en: "Japan +81")
        case .uk:
            return LocalizedText(zhCN: "英国 +44", zhTW: "英國 +44", en: "United Kingdom +44")
        }
    }

    public var shortBadge: String {
        switch self {
        case .cnMainland: return "🇨🇳 +86"
        case .hongKong: return "🇭🇰 +852"
        case .macau: return "🇲🇴 +853"
        case .taiwan: return "🇹🇼 +886"
        case .usCanada: return "🇺🇸 +1"
        case .singapore: return "🇸🇬 +65"
        case .japan: return "🇯🇵 +81"
        case .uk: return "🇬🇧 +44"
        }
    }
}

public struct ValidatedPhoneNumber: Codable, Sendable, Equatable {
    public let region: PhoneCountryDialCode
    public let nationalDigits: String
    public let e164: String
    public let maskedDisplay: String

    public init(region: PhoneCountryDialCode, nationalDigits: String) {
        self.region = region
        self.nationalDigits = nationalDigits
        self.e164 = "\(region.dialPrefix)\(nationalDigits)"
        self.maskedDisplay = PhoneNumberValidator.mask(region: region, nationalDigits: nationalDigits)
    }
}

public enum PhoneNumberValidator {
    /// Extracts ASCII digits from raw user input, stripping spaces, hyphens, and parentheses.
    public static func sanitizeDigits(_ rawInput: String) -> String {
        String(rawInput.unicodeScalars.filter { $0.value >= 48 && $0.value <= 57 })
    }

    /// Validates a phone number for the selected dial region and returns a normalized `ValidatedPhoneNumber`.
    public static func validate(rawNumber: String, region: PhoneCountryDialCode) -> ValidatedPhoneNumber? {
        var digits = sanitizeDigits(rawNumber)
        let prefixDigits = sanitizeDigits(region.dialPrefix)

        // Strip duplicated country prefix if user pasted full number (e.g. "8613800138000")
        if digits.count > prefixDigits.count + 7, digits.hasPrefix(prefixDigits) {
            digits = String(digits.dropFirst(prefixDigits.count))
        }

        switch region {
        case .cnMainland:
            guard digits.count == 11,
                  let first = digits.first,
                  first == "1",
                  let second = digits.dropFirst().first,
                  ("3"..."9").contains(second)
            else {
                return nil
            }
        case .hongKong, .macau, .singapore:
            guard digits.count == 8 else { return nil }
        case .taiwan:
            if digits.count == 10, digits.hasPrefix("09") {
                digits = String(digits.dropFirst())
            }
            guard digits.count == 9, digits.hasPrefix("9") else { return nil }
        case .usCanada:
            guard digits.count == 10, let first = digits.first, first != "0", first != "1" else {
                return nil
            }
        case .japan, .uk:
            if digits.hasPrefix("0"), digits.count >= 10 {
                digits = String(digits.dropFirst())
            }
            guard (9...10).contains(digits.count) else { return nil }
        }

        return ValidatedPhoneNumber(region: region, nationalDigits: digits)
    }

    public static func mask(region: PhoneCountryDialCode, nationalDigits: String) -> String {
        guard nationalDigits.count >= 7 else {
            return "\(region.dialPrefix) \(nationalDigits)"
        }
        if nationalDigits.count == 11 {
            let head = nationalDigits.prefix(3)
            let tail = nationalDigits.suffix(4)
            return "\(region.dialPrefix) \(head)****\(tail)"
        } else if nationalDigits.count >= 8 {
            let head = nationalDigits.prefix(2)
            let tail = nationalDigits.suffix(3)
            return "\(region.dialPrefix) \(head)***\(tail)"
        } else {
            let head = nationalDigits.prefix(2)
            let tail = nationalDigits.suffix(2)
            return "\(region.dialPrefix) \(head)***\(tail)"
        }
    }
}

public struct TarotUserAccount: Codable, Sendable, Equatable, Identifiable {
    public var id: String { userId }
    public let userId: String
    public let provider: TarotAuthProviderKind
    public var displayName: String
    public var maskedPhone: String?
    public var email: String?
    public let createdAt: Date
    public var lastSignedInAt: Date
    public var backendAccessToken: String?

    public init(
        userId: String,
        provider: TarotAuthProviderKind,
        displayName: String,
        maskedPhone: String? = nil,
        email: String? = nil,
        createdAt: Date = Date(),
        lastSignedInAt: Date = Date(),
        backendAccessToken: String? = nil
    ) {
        self.userId = userId
        self.provider = provider
        self.displayName = displayName
        self.maskedPhone = maskedPhone
        self.email = email
        self.createdAt = createdAt
        self.lastSignedInAt = lastSignedInAt
        self.backendAccessToken = backendAccessToken
    }

    /// Compact subtitle for headers and pills (e.g. masked phone or email or display name).
    public var compactBadgeLabel: String {
        let trimmed = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            return trimmed
        }
        if let maskedPhone, !maskedPhone.isEmpty {
            return maskedPhone
        }
        if let email, !email.isEmpty {
            return email
        }
        return "Tarot Seeker"
    }
}

public struct AppleSignInCredentialPayload: Codable, Sendable, Equatable {
    public let appleUserIdentifier: String
    public let fullName: String?
    public let email: String?
    public let identityTokenBase64: String?
    public let authorizationCodeBase64: String?

    public init(
        appleUserIdentifier: String,
        fullName: String? = nil,
        email: String? = nil,
        identityTokenBase64: String? = nil,
        authorizationCodeBase64: String? = nil
    ) {
        self.appleUserIdentifier = appleUserIdentifier
        self.fullName = fullName
        self.email = email
        self.identityTokenBase64 = identityTokenBase64
        self.authorizationCodeBase64 = authorizationCodeBase64
    }
}

public enum OTPDeliveryChannel: Codable, Sendable, Equatable {
    /// Dispatched via configured remote SMS gateway (`TAROT_AUTH_API_BASE_URL`).
    case remoteSMSGateway
    /// Local dynamic OTP generated in serverless Beta mode before an SMS gateway URL is configured.
    case localPreviewCode(String)
}

public struct PhoneOTPChallengeResult: Codable, Sendable, Equatable {
    public let e164Phone: String
    public let maskedPhone: String
    public let cooldownSeconds: Int
    public let expiresAt: Date
    public let deliveryChannel: OTPDeliveryChannel

    public init(
        e164Phone: String,
        maskedPhone: String,
        cooldownSeconds: Int,
        expiresAt: Date,
        deliveryChannel: OTPDeliveryChannel
    ) {
        self.e164Phone = e164Phone
        self.maskedPhone = maskedPhone
        self.cooldownSeconds = cooldownSeconds
        self.expiresAt = expiresAt
        self.deliveryChannel = deliveryChannel
    }

    public var previewCodeIfLocal: String? {
        if case let .localPreviewCode(code) = deliveryChannel {
            return code
        }
        return nil
    }
}

public enum TarotAuthError: Error, Sendable, Equatable {
    case agreementRequired
    case invalidPhoneNumber
    case cooldownActive(remainingSeconds: Int)
    case challengeNotFound
    case expiredVerificationCode
    case invalidVerificationCode
    case tooManyAttempts
    case appleAuthorizationCancelled
    case appleAuthorizationFailed(String)
    case remoteGatewayFailed(String)

    public func localizedMessage(for locale: TarotLocale) -> String {
        switch self {
        case .agreementRequired:
            return LocalizedText(
                zhCN: "请先阅读并勾选同意《用户服务协议》与《隐私保护指引》",
                zhTW: "請先閱讀並勾選同意《用戶服務協議》與《隱私保護指引》",
                en: "Please review and accept the Terms of Service and Privacy Notice first."
            ).resolve(locale)

        case .invalidPhoneNumber:
            return LocalizedText(
                zhCN: "请输入正确格式的手机号码",
                zhTW: "請輸入正確格式的手機號碼",
                en: "Please enter a valid mobile phone number."
            ).resolve(locale)

        case let .cooldownActive(seconds):
            return LocalizedText(
                zhCN: "发送过于频繁，请在 \(seconds) 秒后重试",
                zhTW: "發送過於頻繁，請在 \(seconds) 秒後重試",
                en: "Please wait \(seconds)s before requesting another code."
            ).resolve(locale)

        case .challengeNotFound:
            return LocalizedText(
                zhCN: "请先点击「获取验证码」",
                zhTW: "請先點擊「獲取驗證碼」",
                en: "Please request a verification code first."
            ).resolve(locale)

        case .expiredVerificationCode:
            return LocalizedText(
                zhCN: "验证码已过期，请重新获取",
                zhTW: "驗證碼已過期，請重新獲取",
                en: "Verification code expired. Please request a new code."
            ).resolve(locale)

        case .invalidVerificationCode:
            return LocalizedText(
                zhCN: "6 位验证码不正确，请核对后重试",
                zhTW: "6 位驗證碼不正確，請核對後重試",
                en: "Incorrect 6-digit verification code. Please check and try again."
            ).resolve(locale)

        case .tooManyAttempts:
            return LocalizedText(
                zhCN: "验证码连续输错次数过多，请重新获取新验证码",
                zhTW: "驗證碼連續輸錯次數過多，請重新獲取新驗證碼",
                en: "Too many incorrect attempts. Please request a fresh code."
            ).resolve(locale)

        case .appleAuthorizationCancelled:
            return LocalizedText(
                zhCN: "已取消 Apple 登录授权",
                zhTW: "已取消 Apple 登入授權",
                en: "Sign in with Apple was cancelled."
            ).resolve(locale)

        case let .appleAuthorizationFailed(reason):
            return LocalizedText(
                zhCN: "Apple 登录未能完成：\(reason)",
                zhTW: "Apple 登入未能完成：\(reason)",
                en: "Sign in with Apple failed: \(reason)"
            ).resolve(locale)

        case let .remoteGatewayFailed(reason):
            return LocalizedText(
                zhCN: "认证服务连接异常：\(reason)",
                zhTW: "認證服務連線異常：\(reason)",
                en: "Authentication service error: \(reason)"
            ).resolve(locale)
        }
    }
}

public protocol TarotAuthenticationServing: Sendable {
    var currentAccount: TarotUserAccount? { get }
    var isRemoteSMSGatewayConfigured: Bool { get }

    func sendPhoneOTP(region: PhoneCountryDialCode, rawPhone: String) async throws -> PhoneOTPChallengeResult
    func verifyPhoneOTP(region: PhoneCountryDialCode, rawPhone: String, code: String) async throws -> TarotUserAccount
    func signInWithApple(credential: AppleSignInCredentialPayload) async throws -> TarotUserAccount
    func updateDisplayName(_ newName: String) throws -> TarotUserAccount
    func signOut()
    func deleteCurrentAccount() -> String?
}

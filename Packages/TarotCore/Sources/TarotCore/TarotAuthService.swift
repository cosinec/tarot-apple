import Foundation
#if canImport(Security)
import Security
#endif
import TarotKit

/// Keychain-first secure account vault with automatic fallback to `UserDefaults`
/// when running in unsigned Simulator / SwiftPM test sandboxes (`errSecMissingEntitlement`).
public final class TarotSecureAccountVault: @unchecked Sendable {
    private let serviceIdentifier: String
    private let defaults: UserDefaults
    private let preferKeychain: Bool
    private let lock = NSLock()
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    private enum AccountKeys {
        static let activeSession = "active_account_session"
        static let knownProfiles = "known_account_profiles"
    }

    public init(
        serviceIdentifier: String = "io.cosine.tarot.auth.v1",
        userDefaults: UserDefaults = .standard,
        preferKeychain: Bool = true
    ) {
        self.serviceIdentifier = serviceIdentifier
        self.defaults = userDefaults
        self.preferKeychain = preferKeychain

        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        self.encoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec
    }

    public func loadActiveAccount() -> TarotUserAccount? {
        lock.lock()
        defer { lock.unlock() }
        guard let data = readRawData(accountKey: AccountKeys.activeSession) else {
            return nil
        }
        return try? decoder.decode(TarotUserAccount.self, from: data)
    }

    public func saveActiveAccount(_ account: TarotUserAccount?) {
        lock.lock()
        defer { lock.unlock() }
        guard let account else {
            deleteRawData(accountKey: AccountKeys.activeSession)
            return
        }
        if let data = try? encoder.encode(account) {
            writeRawData(data, accountKey: AccountKeys.activeSession)
        }
        var directory = loadKnownProfilesLocked()
        directory[account.userId] = account
        saveKnownProfilesLocked(directory)
    }

    public func knownAccount(for userId: String) -> TarotUserAccount? {
        lock.lock()
        defer { lock.unlock() }
        return loadKnownProfilesLocked()[userId]
    }

    public func removeAccountPermanently(userId: String) {
        lock.lock()
        defer { lock.unlock() }
        if let activeData = readRawData(accountKey: AccountKeys.activeSession),
           let active = try? decoder.decode(TarotUserAccount.self, from: activeData),
           active.userId == userId
        {
            deleteRawData(accountKey: AccountKeys.activeSession)
        }
        var directory = loadKnownProfilesLocked()
        directory.removeValue(forKey: userId)
        saveKnownProfilesLocked(directory)
    }

    private func fallbackDefaultsKey(for accountKey: String) -> String {
        "\(serviceIdentifier).\(accountKey)"
    }

    private func loadKnownProfilesLocked() -> [String: TarotUserAccount] {
        guard let data = readRawData(accountKey: AccountKeys.knownProfiles),
              let decoded = try? decoder.decode([String: TarotUserAccount].self, from: data)
        else {
            return [:]
        }
        return decoded
    }

    private func saveKnownProfilesLocked(_ profiles: [String: TarotUserAccount]) {
        guard let data = try? encoder.encode(profiles) else { return }
        writeRawData(data, accountKey: AccountKeys.knownProfiles)
    }

    private func writeRawData(_ data: Data, accountKey: String) {
        var wroteToKeychain = false
        #if canImport(Security)
        if preferKeychain {
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: serviceIdentifier,
                kSecAttrAccount as String: accountKey,
            ]
            let attributes: [String: Any] = [
                kSecValueData as String: data,
                kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            ]
            let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
            if updateStatus == errSecSuccess {
                wroteToKeychain = true
            } else if updateStatus == errSecItemNotFound {
                var addQuery = query
                addQuery[kSecValueData as String] = data
                addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
                let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
                wroteToKeychain = (addStatus == errSecSuccess)
            }
        }
        #endif

        // Always keep UserDefaults fallback synchronized when Keychain is disabled or unavailable in unsigned simulator
        if !wroteToKeychain {
            defaults.set(data, forKey: fallbackDefaultsKey(for: accountKey))
        } else {
            defaults.removeObject(forKey: fallbackDefaultsKey(for: accountKey))
        }
    }

    private func readRawData(accountKey: String) -> Data? {
        #if canImport(Security)
        if preferKeychain {
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: serviceIdentifier,
                kSecAttrAccount as String: accountKey,
                kSecReturnData as String: true as CFBoolean,
                kSecMatchLimit as String: kSecMatchLimitOne,
            ]
            var item: CFTypeRef?
            let status = SecItemCopyMatching(query as CFDictionary, &item)
            if status == errSecSuccess, let data = item as? Data {
                return data
            }
        }
        #endif
        return defaults.data(forKey: fallbackDefaultsKey(for: accountKey))
    }

    private func deleteRawData(accountKey: String) {
        #if canImport(Security)
        if preferKeychain {
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: serviceIdentifier,
                kSecAttrAccount as String: accountKey,
            ]
            _ = SecItemDelete(query as CFDictionary)
        }
        #endif
        defaults.removeObject(forKey: fallbackDefaultsKey(for: accountKey))
    }
}

/// Production authentication coordinator supporting native Sign in with Apple (`ASAuthorizationAppleIDCredential`)
/// and Phone Number + 6-digit SMS OTP (remote HTTP SMS gateway when `TAROT_AUTH_API_BASE_URL` is configured,
/// with transparent dynamic OTP preview in serverless Beta mode).
public final class DefaultTarotAuthService: TarotAuthenticationServing, @unchecked Sendable {
    private struct PendingOTPChallenge: Sendable {
        let validatedPhone: ValidatedPhoneNumber
        let expectedCode: String?
        let sentAt: Date
        let expiresAt: Date
        var failedAttempts: Int
    }

    private let vault: TarotSecureAccountVault
    private let remoteBaseURL: URL?
    private let urlSession: URLSession
    private let cooldownSeconds: Int
    private let codeTTLSeconds: TimeInterval
    private let maxFailedAttempts: Int
    private let nowProvider: @Sendable () -> Date
    private let lock = NSLock()

    private var rng: any TarotRandomSource
    private var activeAccountStorage: TarotUserAccount?
    private var challengesByE164: [String: PendingOTPChallenge] = [:]

    public var currentAccount: TarotUserAccount? {
        lock.lock()
        defer { lock.unlock() }
        return activeAccountStorage
    }

    public var isRemoteSMSGatewayConfigured: Bool {
        remoteBaseURL != nil
    }

    public init(
        vault: TarotSecureAccountVault,
        remoteBaseURL: URL? = DefaultTarotAuthService.resolveConfiguredBaseURL(),
        urlSession: URLSession = .shared,
        cooldownSeconds: Int = 60,
        codeTTLSeconds: TimeInterval = 300,
        maxFailedAttempts: Int = 5,
        randomSource: (any TarotRandomSource)? = nil,
        nowProvider: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.vault = vault
        self.remoteBaseURL = remoteBaseURL
        self.urlSession = urlSession
        self.cooldownSeconds = max(0, cooldownSeconds)
        self.codeTTLSeconds = max(30, codeTTLSeconds)
        self.maxFailedAttempts = max(1, maxFailedAttempts)
        self.rng = randomSource ?? SystemTarotRandomSource()
        self.nowProvider = nowProvider
        self.activeAccountStorage = vault.loadActiveAccount()
    }

    public static func resolveConfiguredBaseURL(bundle: Bundle = .main) -> URL? {
        guard let raw = bundle.object(forInfoDictionaryKey: "TAROT_AUTH_API_BASE_URL") as? String else {
            return nil
        }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let url = URL(string: trimmed),
              let scheme = url.scheme?.lowercased(),
              scheme == "https"
        else {
            return nil
        }
        return url
    }

    public func sendPhoneOTP(
        region: PhoneCountryDialCode,
        rawPhone: String
    ) async throws -> PhoneOTPChallengeResult {
        guard let validated = PhoneNumberValidator.validate(rawNumber: rawPhone, region: region) else {
            throw TarotAuthError.invalidPhoneNumber
        }

        let now = nowProvider()
        let remaining = remainingCooldownSecondsLocked(e164: validated.e164, now: now)
        if remaining > 0 {
            throw TarotAuthError.cooldownActive(remainingSeconds: remaining)
        }

        if let baseURL = remoteBaseURL {
            try await dispatchRemoteSMSSend(baseURL: baseURL, phone: validated)
            let expiresAt = now.addingTimeInterval(codeTTLSeconds)
            storeChallengeLocked(
                PendingOTPChallenge(
                    validatedPhone: validated,
                    expectedCode: nil,
                    sentAt: now,
                    expiresAt: expiresAt,
                    failedAttempts: 0
                )
            )
            return PhoneOTPChallengeResult(
                e164Phone: validated.e164,
                maskedPhone: validated.maskedDisplay,
                cooldownSeconds: cooldownSeconds,
                expiresAt: expiresAt,
                deliveryChannel: .remoteSMSGateway
            )
        }

        let generatedCode = generateSixDigitCodeLocked()
        let expiresAt = now.addingTimeInterval(codeTTLSeconds)
        storeChallengeLocked(
            PendingOTPChallenge(
                validatedPhone: validated,
                expectedCode: generatedCode,
                sentAt: now,
                expiresAt: expiresAt,
                failedAttempts: 0
            )
        )

        return PhoneOTPChallengeResult(
            e164Phone: validated.e164,
            maskedPhone: validated.maskedDisplay,
            cooldownSeconds: cooldownSeconds,
            expiresAt: expiresAt,
            deliveryChannel: .localPreviewCode(generatedCode)
        )
    }

    public func verifyPhoneOTP(
        region: PhoneCountryDialCode,
        rawPhone: String,
        code: String
    ) async throws -> TarotUserAccount {
        guard let validated = PhoneNumberValidator.validate(rawNumber: rawPhone, region: region) else {
            throw TarotAuthError.invalidPhoneNumber
        }
        let sanitizedCode = PhoneNumberValidator.sanitizeDigits(code)
        guard sanitizedCode.count == 6 else {
            throw TarotAuthError.invalidVerificationCode
        }

        let now = nowProvider()

        if let baseURL = remoteBaseURL {
            let remoteAccount = try await verifyRemoteSMSCode(
                baseURL: baseURL,
                phone: validated,
                code: sanitizedCode,
                now: now
            )
            persistSignedInAccountLocked(remoteAccount)
            return remoteAccount
        }

        try verifyLocalChallengeLocked(e164: validated.e164, code: sanitizedCode, now: now)

        let userId = "phone:\(validated.e164)"
        let suffix = String(validated.nationalDigits.suffix(4))
        let existing = vault.knownAccount(for: userId)
        let account = TarotUserAccount(
            userId: userId,
            provider: .phone,
            displayName: existing?.displayName ?? "星旅人 \(suffix)",
            maskedPhone: validated.maskedDisplay,
            email: existing?.email,
            createdAt: existing?.createdAt ?? now,
            lastSignedInAt: now,
            backendAccessToken: nil
        )
        persistSignedInAccountLocked(account)
        return account
    }

    public func signInWithApple(credential: AppleSignInCredentialPayload) async throws -> TarotUserAccount {
        let subject = credential.appleUserIdentifier.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !subject.isEmpty else {
            throw TarotAuthError.appleAuthorizationFailed("Missing Apple subject identifier")
        }

        let now = nowProvider()
        let userId = "apple:\(subject)"
        let existing = vault.knownAccount(for: userId)

        let incomingName = credential.fullName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let incomingEmail = credential.email?.trimmingCharacters(in: .whitespacesAndNewlines)

        let resolvedEmail = (incomingEmail?.isEmpty == false) ? incomingEmail : existing?.email
        let fallbackAlias: String = {
            if let emailPrefix = resolvedEmail?.split(separator: "@").first, !emailPrefix.isEmpty {
                return String(emailPrefix)
            }
            return "Apple 星旅人"
        }()
        let resolvedName: String = {
            if let incomingName, !incomingName.isEmpty {
                return incomingName
            }
            if let existingName = existing?.displayName, !existingName.isEmpty {
                return existingName
            }
            return fallbackAlias
        }()

        var remoteToken: String? = existing?.backendAccessToken
        if let baseURL = remoteBaseURL {
            remoteToken = try? await exchangeRemoteAppleToken(baseURL: baseURL, credential: credential)
        }

        let account = TarotUserAccount(
            userId: userId,
            provider: .apple,
            displayName: resolvedName,
            maskedPhone: existing?.maskedPhone,
            email: resolvedEmail,
            createdAt: existing?.createdAt ?? now,
            lastSignedInAt: now,
            backendAccessToken: remoteToken
        )
        persistSignedInAccountLocked(account)
        return account
    }

    public func updateDisplayName(_ newName: String) throws -> TarotUserAccount {
        lock.lock()
        defer { lock.unlock() }
        guard var current = activeAccountStorage else {
            throw TarotAuthError.appleAuthorizationFailed("Not signed in")
        }
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return current
        }
        current.displayName = String(trimmed.prefix(24))
        activeAccountStorage = current
        vault.saveActiveAccount(current)
        return current
    }

    public func signOut() {
        lock.lock()
        defer { lock.unlock() }
        activeAccountStorage = nil
        vault.saveActiveAccount(nil)
    }

    public func deleteCurrentAccount() -> String? {
        lock.lock()
        defer { lock.unlock() }
        guard let userId = activeAccountStorage?.userId else {
            return nil
        }
        activeAccountStorage = nil
        vault.removeAccountPermanently(userId: userId)
        return userId
    }

    // MARK: - Synchronized Helpers

    private func remainingCooldownSecondsLocked(e164: String, now: Date) -> Int {
        lock.lock()
        defer { lock.unlock() }
        guard cooldownSeconds > 0, let existing = challengesByE164[e164] else {
            return 0
        }
        let elapsed = Int(now.timeIntervalSince(existing.sentAt))
        return max(0, cooldownSeconds - elapsed)
    }

    private func storeChallengeLocked(_ challenge: PendingOTPChallenge) {
        lock.lock()
        defer { lock.unlock() }
        challengesByE164[challenge.validatedPhone.e164] = challenge
    }

    private func generateSixDigitCodeLocked() -> String {
        lock.lock()
        defer { lock.unlock() }
        let value = 100_000 + Int(rng.nextUInt64() % 900_000)
        return String(value)
    }

    private func verifyLocalChallengeLocked(e164: String, code: String, now: Date) throws {
        lock.lock()
        defer { lock.unlock() }
        guard var challenge = challengesByE164[e164] else {
            throw TarotAuthError.challengeNotFound
        }
        guard now <= challenge.expiresAt else {
            challengesByE164.removeValue(forKey: e164)
            throw TarotAuthError.expiredVerificationCode
        }
        guard challenge.failedAttempts < maxFailedAttempts else {
            challengesByE164.removeValue(forKey: e164)
            throw TarotAuthError.tooManyAttempts
        }
        guard challenge.expectedCode == code else {
            challenge.failedAttempts += 1
            if challenge.failedAttempts >= maxFailedAttempts {
                challengesByE164.removeValue(forKey: e164)
                throw TarotAuthError.tooManyAttempts
            }
            challengesByE164[e164] = challenge
            throw TarotAuthError.invalidVerificationCode
        }
        challengesByE164.removeValue(forKey: e164)
    }

    private func persistSignedInAccountLocked(_ account: TarotUserAccount) {
        lock.lock()
        defer { lock.unlock() }
        activeAccountStorage = account
        vault.saveActiveAccount(account)
    }

    // MARK: - Remote HTTP Gateway Adapters

    private struct RemoteSMSSendPayload: Encodable {
        let phone: String
        let region: String
    }

    private struct RemoteSMSVerifyPayload: Encodable {
        let phone: String
        let code: String
    }

    private struct RemoteAuthTokenResponse: Decodable {
        let userId: String?
        let displayName: String?
        let accessToken: String?
    }

    private func dispatchRemoteSMSSend(baseURL: URL, phone: ValidatedPhoneNumber) async throws {
        let endpoint = baseURL.appendingPathComponent("v1/auth/sms/send")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(
            RemoteSMSSendPayload(phone: phone.e164, region: phone.region.rawValue)
        )

        let (_, response) = try await urlSession.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            let code = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw TarotAuthError.remoteGatewayFailed("HTTP \(code)")
        }
    }

    private func verifyRemoteSMSCode(
        baseURL: URL,
        phone: ValidatedPhoneNumber,
        code: String,
        now: Date
    ) async throws -> TarotUserAccount {
        let endpoint = baseURL.appendingPathComponent("v1/auth/sms/verify")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(
            RemoteSMSVerifyPayload(phone: phone.e164, code: code)
        )

        let (data, response) = try await urlSession.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw TarotAuthError.remoteGatewayFailed("Invalid response")
        }
        if http.statusCode == 400 || http.statusCode == 401 {
            throw TarotAuthError.invalidVerificationCode
        }
        guard (200...299).contains(http.statusCode) else {
            throw TarotAuthError.remoteGatewayFailed("HTTP \(http.statusCode)")
        }

        let parsed = try? JSONDecoder().decode(RemoteAuthTokenResponse.self, from: data)
        let userId = parsed?.userId ?? "phone:\(phone.e164)"
        let existing = vault.knownAccount(for: userId)
        let suffix = String(phone.nationalDigits.suffix(4))
        return TarotUserAccount(
            userId: userId,
            provider: .phone,
            displayName: parsed?.displayName ?? existing?.displayName ?? "星旅人 \(suffix)",
            maskedPhone: phone.maskedDisplay,
            email: existing?.email,
            createdAt: existing?.createdAt ?? now,
            lastSignedInAt: now,
            backendAccessToken: parsed?.accessToken
        )
    }

    private func exchangeRemoteAppleToken(
        baseURL: URL,
        credential: AppleSignInCredentialPayload
    ) async throws -> String? {
        let endpoint = baseURL.appendingPathComponent("v1/auth/apple")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(credential)

        let (data, response) = try await urlSession.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            return nil
        }
        let parsed = try? JSONDecoder().decode(RemoteAuthTokenResponse.self, from: data)
        return parsed?.accessToken
    }
}

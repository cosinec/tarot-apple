#if canImport(AuthenticationServices)
import AuthenticationServices
#endif
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif
import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

// MARK: - Native Sign in with Apple Coordinator (`AuthenticationServices`)

#if canImport(AuthenticationServices)
@MainActor
final class AppleSignInCoordinator: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    private var activeController: ASAuthorizationController?
    private var onCompletion: ((Result<AppleSignInCredentialPayload, TarotAuthError>) -> Void)?

    func startSignInFlow(
        completion: @escaping @MainActor (Result<AppleSignInCredentialPayload, TarotAuthError>) -> Void
    ) {
        self.onCompletion = completion

        // Dedicated CI Simulator hook when no iCloud Apple ID is signed into headless runner Settings
        if ProcessInfo.processInfo.arguments.contains("--ui-testing-mock-apple-auth") {
            let mockPayload = AppleSignInCredentialPayload(
                appleUserIdentifier: "001892.uitest.apple.seeker",
                fullName: "Aether Apple Seeker",
                email: "seeker@privaterelay.appleid.com"
            )
            completion(.success(mockPayload))
            return
        }

        let provider = ASAuthorizationAppleIDProvider()
        let request = provider.createRequest()
        request.requestedScopes = [.fullName, .email]

        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        self.activeController = controller
        controller.performRequests()
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        #if canImport(UIKit)
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        if let keyWindow = scenes.flatMap(\.windows).first(where: \.isKeyWindow) {
            return keyWindow
        }
        if let anyWindow = scenes.flatMap(\.windows).first {
            return anyWindow
        }
        return ASPresentationAnchor()
        #elseif canImport(AppKit)
        return NSApplication.shared.keyWindow ?? NSApplication.shared.windows.first ?? ASPresentationAnchor()
        #endif
    }

    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        let result: Result<AppleSignInCredentialPayload, TarotAuthError>
        if let appleCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let formattedName: String? = {
                guard let components = appleCredential.fullName else { return nil }
                let formatted = PersonNameComponentsFormatter().string(from: components)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                return formatted.isEmpty ? nil : formatted
            }()
            let idToken = appleCredential.identityToken.map { $0.base64EncodedString() }
            let authCode = appleCredential.authorizationCode.map { $0.base64EncodedString() }
            let payload = AppleSignInCredentialPayload(
                appleUserIdentifier: appleCredential.user,
                fullName: formattedName,
                email: appleCredential.email,
                identityTokenBase64: idToken,
                authorizationCodeBase64: authCode
            )
            result = .success(payload)
        } else {
            result = .failure(.appleAuthorizationFailed("Unexpected credential type"))
        }

        Task { @MainActor [weak self] in
            guard let self else { return }
            self.activeController = nil
            self.onCompletion?(result)
            self.onCompletion = nil
        }
    }

    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: any Error
    ) {
        let mappedError: TarotAuthError
        if let authError = error as? ASAuthorizationError, authError.code == .canceled {
            mappedError = .appleAuthorizationCancelled
        } else {
            mappedError = .appleAuthorizationFailed(error.localizedDescription)
        }

        Task { @MainActor [weak self] in
            guard let self else { return }
            self.activeController = nil
            self.onCompletion?(.failure(mappedError))
            self.onCompletion = nil
        }
    }
}
#endif

// MARK: - Welcome & Sign-In Overlay (Sign in with Apple + Phone OTP)

public struct TarotAuthOverlayView: View {
    private enum LegalDocumentKind: String, Identifiable {
        case terms
        case privacy
        var id: String { rawValue }
    }

    @Bindable var store: TarotAppStore
    @Environment(\.tarotPalette) private var palette
    @State private var inspectedLegalDoc: LegalDocumentKind?
    #if canImport(AuthenticationServices)
    @State private var appleCoordinator = AppleSignInCoordinator()
    #endif

    public init(store: TarotAppStore) {
        self.store = store
    }

    private func dismissKeyboardIfNeeded() {
        #if canImport(UIKit)
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        #endif
    }

    public var body: some View {
        ZStack {
            TarotModalSheetBackground(palette: palette)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: TarotSpacing.lg) {
                    topBar

                    heroHeader

                    if let errorMessage = store.authErrorBannerMessage {
                        errorBanner(message: errorMessage)
                    }

                    mainAuthGlassCard

                    guestEscapeButton
                }
                .padding(.horizontal, TarotSpacing.md)
                .padding(.top, TarotSpacing.md)
                .padding(.bottom, TarotSpacing.xxl)
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }

            if let legalKind = inspectedLegalDoc {
                legalReaderOverlay(kind: legalKind)
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
                    .zIndex(5)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.auth.overlay")
    }

    private var topBar: some View {
        HStack {
            TarotStatusPill(
                TarotStrings.authWelcomeBadge.resolve(store.locale),
                tone: .gold,
                showDot: true
            )

            Spacer()

            // Instant trilingual switcher directly accessible on the Login Gate
            Menu {
                ForEach(TarotLocale.allCases) { option in
                    Button {
                        store.setLocale(option)
                    } label: {
                        HStack {
                            Text(option.displayName)
                            if option == store.locale {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "globe")
                        .tarotFont(.support, weight: .semibold)
                    Text(store.locale.shortBadge)
                        .tarotFont(.support, weight: .semibold)
                }
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
            }
            #if os(macOS)
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            #endif
            .accessibilityIdentifier("tarot.auth.localeSwitcher")

            Button {
                store.continueAsGuest()
            } label: {
                Image(systemName: "xmark")
                    .tarotFont(.support, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .frame(width: 34, height: 34)
                    .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityIdentifier("tarot.auth.close")
        }
    }

    private var heroHeader: some View {
        VStack(spacing: TarotSpacing.sm) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(rgba: palette.accentGold).opacity(0.28),
                                Color(rgba: palette.nebulaGlowPrimary).opacity(0.08),
                                .clear,
                            ],
                            center: .center,
                            startRadius: 6,
                            endRadius: 48
                        )
                    )
                    .frame(width: 88, height: 88)

                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(Color(rgba: palette.accentGold))
                    .frame(width: 68, height: 68)
                    .tarotGlassSurface(.elevated, cornerRadius: 34)
            }

            Text(TarotStrings.authWelcomeTitle.resolve(store.locale))
                .tarotFont(.heroTitle)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("tarot.auth.title")

            Text(TarotStrings.authWelcomeSubtitle.resolve(store.locale))
                .tarotFont(.body)
                .foregroundStyle(Color(rgba: palette.textSecondary))
                .multilineTextAlignment(.center)
                .padding(.horizontal, TarotSpacing.xs)
        }
    }

    private func errorBanner(message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .tarotFont(.control, weight: .semibold)
                .foregroundStyle(Color(rgba: palette.statusCaution))

            Text(message)
                .tarotFont(.body, weight: .medium)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, TarotSpacing.md)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                .fill(Color(rgba: palette.statusCaution).opacity(0.16))
                .overlay(
                    RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                        .strokeBorder(Color(rgba: palette.statusCaution).opacity(0.45), lineWidth: 1)
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("tarot.auth.errorBanner")
    }

    private var mainAuthGlassCard: some View {
        VStack(alignment: .leading, spacing: TarotSpacing.md) {
            // 1. Primary Apple HIG Sign in with Apple CTA
            appleSignInButton

            // 2–6. Phone OTP sign-in, shown only when `enablePhoneLogin` is on (needs a real SMS gateway first)
            if store.featureFlags.enablePhoneLogin {
                // 2. Divider ("或使用手机号验证码登录")
                HStack(spacing: 10) {
                    Rectangle()
                        .fill(Color(rgba: palette.cardDivider))
                        .frame(height: 1)
                    Text(TarotStrings.authOrPhoneDivider.resolve(store.locale))
                        .tarotFont(.support, weight: .medium)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                    Rectangle()
                        .fill(Color(rgba: palette.cardDivider))
                        .frame(height: 1)
                }
                .padding(.vertical, 2)

                // 3. Phone Region + Mobile Number Input Row
                phoneInputRow

                // 4. 6-Digit SMS OTP Input + Send/Countdown Row
                otpInputRow

                // 5. Sent hint & Serverless Beta instant OTP preview banner
                if let challenge = store.authActiveChallenge {
                    otpChallengeFeedbackSection(challenge: challenge)
                }

                // 6. Phone Verify & Sign In CTA
                Button {
                    dismissKeyboardIfNeeded()
                    Task {
                        await store.verifyPhoneAndSignIn()
                    }
                } label: {
                    HStack(spacing: 8) {
                        if store.authIsBusy {
                            ProgressView()
                                .controlSize(.small)
                        } else {
                            Image(systemName: "checkmark.shield.fill")
                        }
                        Text(TarotStrings.verifyPhoneSignInButton.resolve(store.locale))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
                .disabled(store.authIsBusy)
                .accessibilityIdentifier("tarot.auth.verifyPhoneSignIn")
            }

            // 7. Terms of Service & Privacy Notice Consent Row
            agreementRow
                .padding(.top, 4)
        }
        .padding(TarotSpacing.lg)
        .tarotGlassSurface(.elevated, cornerRadius: TarotRadius.lg)
    }

    private var appleSignInButton: some View {
        Button {
            guard store.ensureAgreementBeforeAppleSignIn() else { return }
            #if canImport(AuthenticationServices)
            appleCoordinator.startSignInFlow { result in
                switch result {
                case let .success(payload):
                    Task {
                        await store.completeSignInWithApple(credential: payload)
                    }
                case let .failure(authErr):
                    store.handleAppleSignInError(authErr)
                }
            }
            #else
            store.handleAppleSignInError(.appleAuthorizationFailed("AuthenticationServices unavailable"))
            #endif
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "apple.logo")
                    .tarotFont(.sectionTitle, weight: .semibold, design: .rounded)
                Text(TarotStrings.signInWithAppleButton.resolve(store.locale))
                    .tarotFont(.leadBody, weight: .semibold)
            }
            .foregroundStyle(Color.black)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 50)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white)
            )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .disabled(store.authIsBusy)
        .accessibilityIdentifier("tarot.auth.appleSignIn")
    }

    private var phoneInputRow: some View {
        HStack(spacing: 8) {
            Menu {
                ForEach(PhoneCountryDialCode.allCases) { code in
                    Button {
                        store.authPhoneRegion = code
                    } label: {
                        HStack {
                            Text(code.localizedLabel.resolve(store.locale))
                            if code == store.authPhoneRegion {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(store.authPhoneRegion.shortBadge)
                        .tarotFont(.control, weight: .semibold, monospacedDigits: true)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                    Image(systemName: "chevron.down")
                        .tarotFont(.micro, weight: .bold)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                }
                .padding(.horizontal, 12)
                .frame(height: 48)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                        .fill(Color(rgba: palette.insetFieldFill))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                                .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                        )
                )
            }
            #if os(macOS)
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            #endif
            .accessibilityIdentifier("tarot.auth.regionSelector")

            HStack(spacing: 8) {
                TextField(
                    TarotStrings.phoneInputPlaceholder.resolve(store.locale),
                    text: Binding(
                        get: { store.authPhoneInput },
                        set: { newValue in
                            store.authPhoneInput = String(newValue.prefix(20))
                        }
                    )
                )
                #if os(iOS)
                .keyboardType(.phonePad)
                .textContentType(.telephoneNumber)
                #endif
                .textFieldStyle(.plain)
                .tarotFont(.leadBody, weight: .regular, monospacedDigits: true)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .accessibilityIdentifier("tarot.auth.phoneField")

                if !store.authPhoneInput.isEmpty {
                    Button {
                        store.authPhoneInput = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .tarotFont(.control)
                            .foregroundStyle(Color(rgba: palette.textMuted))
                            .frame(width: 28, height: 28)
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityIdentifier("tarot.auth.clearPhone")
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                    .fill(Color(rgba: palette.insetFieldFill))
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                            .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                    )
            )
        }
    }

    private var otpInputRow: some View {
        let isCoolingDown = store.authResendCountdownSeconds > 0

        return HStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "key.horizontal.fill")
                    .tarotFont(.support, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.accentGold))

                TextField(
                    TarotStrings.otpInputPlaceholder.resolve(store.locale),
                    text: Binding(
                        get: { store.authOTPInput },
                        set: { newValue in
                            let digits = PhoneNumberValidator.sanitizeDigits(newValue)
                            store.authOTPInput = String(digits.prefix(6))
                        }
                    )
                )
                #if os(iOS)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                #endif
                .textFieldStyle(.plain)
                .tarotFont(.leadBody, weight: .semibold, monospacedDigits: true)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .accessibilityIdentifier("tarot.auth.otpField")
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                    .fill(Color(rgba: palette.insetFieldFill))
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                            .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                    )
            )

            Button {
                dismissKeyboardIfNeeded()
                Task {
                    await store.sendPhoneVerificationCode()
                }
            } label: {
                Text(
                    isCoolingDown
                        ? TarotStrings.resendOTPCountdown(store.authResendCountdownSeconds).resolve(store.locale)
                        : TarotStrings.sendOTPButton.resolve(store.locale)
                )
                .tarotFont(.control, weight: .semibold, monospacedDigits: true)
                .foregroundStyle(
                    isCoolingDown
                        ? Color(rgba: palette.textMuted)
                        : Color(rgba: palette.accentGold)
                )
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                        .fill(Color(rgba: palette.accentGold).opacity(isCoolingDown ? 0.06 : 0.14))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                                .strokeBorder(
                                    Color(rgba: palette.accentGold).opacity(isCoolingDown ? 0.18 : 0.45),
                                    lineWidth: 1
                                )
                        )
                )
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .disabled(isCoolingDown || store.authIsBusy)
            .accessibilityIdentifier("tarot.auth.sendOTP")
        }
    }

    private func otpChallengeFeedbackSection(challenge: PhoneOTPChallengeResult) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .tarotFont(.support)
                    .foregroundStyle(Color(rgba: palette.statusPositive))
                Text(TarotStrings.otpSentToPhoneHint(challenge.maskedPhone).resolve(store.locale))
                    .tarotFont(.support, monospacedDigits: true)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
            }

            if let previewCode = challenge.previewCodeIfLocal {
                HStack(spacing: 10) {
                    Image(systemName: "bolt.badge.checkmark.fill")
                        .tarotFont(.control)
                        .foregroundStyle(Color(rgba: palette.accentGold))

                    Text(TarotStrings.betaLocalOTPPreviewHint(previewCode).resolve(store.locale))
                        .tarotFont(.support, weight: .medium, monospacedDigits: true)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Button {
                        dismissKeyboardIfNeeded()
                        store.autofillBetaPreviewOTP()
                    } label: {
                        Text(TarotStrings.autofillPreviewOTPButton.resolve(store.locale))
                            .tarotFont(.support, weight: .bold)
                            .foregroundStyle(Color(rgba: palette.canvasBottom))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color(rgba: palette.accentGold)))
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityIdentifier("tarot.auth.autofillOTP")
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .fill(Color(rgba: palette.accentGold).opacity(0.12))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                .strokeBorder(Color(rgba: palette.accentGold).opacity(0.35), lineWidth: 1)
                        )
                )
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("tarot.auth.betaOTPPreview")
            }
        }
    }

    private var agreementRow: some View {
        HStack(alignment: .top, spacing: 8) {
            Button {
                store.toggleAuthAgreement()
            } label: {
                Image(systemName: store.authHasAcceptedAgreement ? "checkmark.circle.fill" : "circle")
                    .tarotFont(.sectionTitle, weight: .semibold, design: .rounded)
                    .foregroundStyle(
                        store.authHasAcceptedAgreement
                            ? Color(rgba: palette.accentGold)
                            : Color(rgba: palette.textMuted)
                    )
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityLabel(TarotStrings.agreementCheckboxPrefix.resolve(store.locale))
            .accessibilityValue(store.authHasAcceptedAgreement ? "1" : "0")
            .accessibilityIdentifier("tarot.auth.agreementToggle")

            VStack(alignment: .leading, spacing: 4) {
                Text(TarotStrings.agreementCheckboxPrefix.resolve(store.locale))
                    .tarotFont(.support)
                    .foregroundStyle(Color(rgba: palette.textSecondary))

                HStack(spacing: 12) {
                    Button {
                        inspectedLegalDoc = .terms
                    } label: {
                        Text(TarotStrings.termsOfServiceTitle.resolve(store.locale))
                            .tarotFont(.support, weight: .semibold)
                            .foregroundStyle(Color(rgba: palette.accentGold))
                            .padding(.vertical, 6)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityIdentifier("tarot.auth.termsButton")

                    Button {
                        inspectedLegalDoc = .privacy
                    } label: {
                        Text(TarotStrings.privacyNoticeTitle.resolve(store.locale))
                            .tarotFont(.support, weight: .semibold)
                            .foregroundStyle(Color(rgba: palette.accentGold))
                            .padding(.vertical, 6)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityIdentifier("tarot.auth.privacyButton")
                }
            }
            .padding(.top, 4)

            Spacer(minLength: 0)
        }
    }

    private var guestEscapeButton: some View {
        Button {
            store.continueAsGuest()
        } label: {
            HStack(spacing: 6) {
                Text(TarotStrings.continueAsGuestButton.resolve(store.locale))
                    .tarotFont(.control, weight: .medium)
                Image(systemName: "arrow.right")
                    .tarotFont(.support, weight: .semibold)
            }
            .foregroundStyle(Color(rgba: palette.textSecondary))
            .padding(.horizontal, TarotSpacing.lg)
            .padding(.vertical, 12)
            .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityIdentifier("tarot.auth.continueAsGuest")
    }

    private func legalReaderOverlay(kind: LegalDocumentKind) -> some View {
        let title = (kind == .terms)
            ? TarotStrings.termsOfServiceTitle.resolve(store.locale)
            : TarotStrings.privacyNoticeTitle.resolve(store.locale)
        let bodyText = (kind == .terms)
            ? TarotStrings.legalTermsBody.resolve(store.locale)
            : TarotStrings.legalPrivacyBody.resolve(store.locale)

        return ZStack {
            Color.black.opacity(0.62)
                .ignoresSafeArea()
                .onTapGesture {
                    inspectedLegalDoc = nil
                }

            VStack(alignment: .leading, spacing: TarotSpacing.md) {
                HStack {
                    Text(title)
                        .tarotFont(.sectionTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                    Spacer()
                    Button {
                        inspectedLegalDoc = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .tarotFont(.heroTitle)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .frame(width: 32, height: 32)
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityIdentifier("tarot.auth.legalClose")
                }

                Text(bodyText)
                    .tarotFont(.body)
                    .foregroundStyle(Color(rgba: palette.textSecondary))

                if let privacyURL = TarotLegalLinks.privacyPolicyURL {
                    Link(destination: privacyURL) {
                        Label(TarotStrings.settingsPrivacyPolicyLink.resolve(store.locale), systemImage: "arrow.up.right")
                            .tarotFont(.support, weight: .semibold)
                            .foregroundStyle(Color(rgba: palette.accentGold))
                    }
                    .accessibilityIdentifier("tarot.auth.legalPrivacyLink")
                }

                Button {
                    if !store.authHasAcceptedAgreement {
                        store.toggleAuthAgreement()
                    }
                    inspectedLegalDoc = nil
                } label: {
                    Text(TarotStrings.agreementCheckboxPrefix.resolve(store.locale))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
                .accessibilityIdentifier("tarot.auth.legalAccept")
            }
            .padding(TarotSpacing.lg)
            .frame(maxWidth: 420)
            .tarotGlassSurface(.elevated, cornerRadius: TarotRadius.lg)
            .padding(.horizontal, TarotSpacing.lg)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.auth.legalOverlay")
    }
}

// MARK: - Account Center Overlay (Profile, Stats, Nickname Edit, Sign Out & Guideline 5.1.1(v) Delete Account)

public struct TarotAccountCenterOverlayView: View {
    @Bindable var store: TarotAppStore
    @Environment(\.tarotPalette) private var palette

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some View {
        ZStack {
            TarotModalSheetBackground(palette: palette)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: TarotSpacing.lg) {
                    headerBar

                    if let account = store.currentAccount {
                        signedInIdentityCard(account: account)
                        constellationStatsCard
                        nicknameEditorCard(account: account)
                        accountSessionActionsCard
                    } else {
                        guestUpsellCard
                    }
                }
                .padding(.horizontal, TarotSpacing.md)
                .padding(.top, TarotSpacing.md)
                .padding(.bottom, TarotSpacing.xxl)
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.account.centerOverlay")
    }

    private var headerBar: some View {
        HStack {
            Text(TarotStrings.accountCenterTitle.resolve(store.locale))
                .tarotFont(.heroTitle)
                .foregroundStyle(Color(rgba: palette.textPrimary))

            Spacer()

            Button {
                store.dismissAccountCenterOverlay()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .tarotFont(.heroTitle)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .frame(width: 38, height: 38)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityIdentifier("tarot.account.close")
        }
    }

    private func signedInIdentityCard(account: TarotUserAccount) -> some View {
        VStack(alignment: .leading, spacing: TarotSpacing.md) {
            HStack(spacing: TarotSpacing.md) {
                ZStack {
                    Circle()
                        .fill(Color(rgba: palette.accentGold).opacity(0.16))
                        .frame(width: 58, height: 58)
                    Image(systemName: account.provider.systemImage)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(Color(rgba: palette.accentGold))
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text(account.compactBadgeLabel)
                        .tarotFont(.sectionTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .accessibilityIdentifier("tarot.account.displayName")

                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) {
                            TarotStatusPill(
                                account.provider.localizedName.resolve(store.locale),
                                tone: .gold,
                                showDot: false,
                                systemImage: account.provider.systemImage
                            )
                            TarotStatusPill(
                                TarotStrings.accountBoundStatusBadge.resolve(store.locale),
                                tone: .positive,
                                showDot: true
                            )
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            TarotStatusPill(
                                account.provider.localizedName.resolve(store.locale),
                                tone: .gold,
                                showDot: false,
                                systemImage: account.provider.systemImage
                            )
                            TarotStatusPill(
                                TarotStrings.accountBoundStatusBadge.resolve(store.locale),
                                tone: .positive,
                                showDot: true
                            )
                        }
                    }
                }

                Spacer(minLength: 0)
            }

            if let contact = account.maskedPhone ?? account.email {
                HStack(spacing: 8) {
                    Image(systemName: account.maskedPhone != nil ? "phone.fill" : "envelope.fill")
                        .tarotFont(.support)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                    Text(contact)
                        .tarotFont(.body, monospacedDigits: true)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                }
            }
        }
        .padding(TarotSpacing.lg)
        .tarotGlassSurface(.elevated, cornerRadius: TarotRadius.lg)
    }

    private var constellationStatsCard: some View {
        HStack(spacing: TarotSpacing.sm) {
            statCell(
                value: "\(store.readings.count)",
                label: TarotStrings.accountStatsReadingsLabel.resolve(store.locale),
                icon: "book.pages.fill"
            )
            statCell(
                value: "\(store.collection.unlockedByCardId.count)/78",
                label: TarotStrings.accountStatsUnlockedLabel.resolve(store.locale),
                icon: "sparkles.rectangle.stack.fill"
            )
            statCell(
                value: "\(store.collection.dailyStreak)",
                label: TarotStrings.accountStatsStreakLabel.resolve(store.locale),
                icon: "flame.fill"
            )
        }
    }

    private func statCell(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .tarotFont(.support, weight: .semibold)
                .foregroundStyle(Color(rgba: palette.accentGold))
            Text(value)
                .tarotFont(.sectionTitle, design: .rounded, monospacedDigits: true)
                .foregroundStyle(Color(rgba: palette.textPrimary))
            Text(label)
                .tarotFont(.support)
                .foregroundStyle(Color(rgba: palette.textSecondary))
                .lineLimit(1)
                .minimumScaleFactor(0.82)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
    }

    private func nicknameEditorCard(account: TarotUserAccount) -> some View {
        VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            Text(TarotStrings.accountDisplayNameLabel.resolve(store.locale))
                .tarotFont(.control, weight: .semibold)
                .foregroundStyle(Color(rgba: palette.textSecondary))

            HStack(spacing: 10) {
                TextField(
                    account.displayName,
                    text: $store.accountNicknameDraft
                )
                .textFieldStyle(.plain)
                .tarotFont(.leadBody, weight: .regular)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .padding(.horizontal, 14)
                .frame(height: 44)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                        .fill(Color(rgba: palette.insetFieldFill))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                                .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                        )
                )
                .accessibilityIdentifier("tarot.account.nicknameField")

                Button {
                    store.saveAccountDisplayName()
                } label: {
                    Text(TarotStrings.saveDisplayNameButton.resolve(store.locale))
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
                .accessibilityIdentifier("tarot.account.saveNickname")
            }
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
    }

    private var accountSessionActionsCard: some View {
        VStack(alignment: .leading, spacing: TarotSpacing.md) {
            Button {
                store.signOutCurrentAccount()
            } label: {
                HStack {
                    Label(TarotStrings.signOutButton.resolve(store.locale), systemImage: "rectangle.portrait.and.arrow.right")
                        .tarotFont(.control, weight: .semibold)
                    Spacer()
                }
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .padding(.horizontal, TarotSpacing.md)
                .frame(height: 48)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityIdentifier("tarot.account.signOut")

            if store.isShowingDeleteAccountConfirm {
                VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                    Label(
                        TarotStrings.deleteAccountConfirmTitle.resolve(store.locale),
                        systemImage: "exclamationmark.octagon.fill"
                    )
                    .tarotFont(.control, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.statusCaution))

                    Text(TarotStrings.deleteAccountConfirmMessage.resolve(store.locale))
                        .tarotFont(.body)
                        .foregroundStyle(Color(rgba: palette.textSecondary))

                    HStack(spacing: 10) {
                        Button {
                            store.isShowingDeleteAccountConfirm = false
                        } label: {
                            Text(TarotStrings.cancelActionLabel.resolve(store.locale))
                                .tarotFont(.control, weight: .semibold)
                                .foregroundStyle(Color(rgba: palette.textPrimary))
                                .frame(maxWidth: .infinity)
                                .frame(height: 42)
                                .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        .accessibilityIdentifier("tarot.account.cancelDelete")

                        Button(role: .destructive) {
                            store.deleteCurrentAccountPermanently()
                        } label: {
                            Text(TarotStrings.confirmDeleteActionLabel.resolve(store.locale))
                                .tarotFont(.control, weight: .bold)
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 42)
                                .background(
                                    Capsule()
                                        .fill(Color(red: 0.84, green: 0.22, blue: 0.28))
                                )
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        .accessibilityIdentifier("tarot.account.confirmDelete")
                    }
                    .padding(.top, 4)
                }
                .padding(TarotSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                        .fill(Color(red: 0.84, green: 0.22, blue: 0.28).opacity(0.14))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                                .strokeBorder(Color(red: 0.84, green: 0.22, blue: 0.28).opacity(0.45), lineWidth: 1)
                        )
                )
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("tarot.account.deleteConfirmCard")
            } else {
                Button(role: .destructive) {
                    store.isShowingDeleteAccountConfirm = true
                } label: {
                    HStack {
                        Label(TarotStrings.deleteAccountButton.resolve(store.locale), systemImage: "trash.fill")
                            .tarotFont(.control, weight: .semibold)
                        Spacer()
                    }
                    .foregroundStyle(Color(rgba: palette.statusCaution))
                    .padding(.horizontal, TarotSpacing.md)
                    .frame(height: 44)
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle())
                .accessibilityIdentifier("tarot.account.deleteRequest")
            }
        }
    }

    private var guestUpsellCard: some View {
        VStack(alignment: .leading, spacing: TarotSpacing.md) {
            Text(TarotStrings.guestModeCardTitle.resolve(store.locale))
                .tarotFont(.sectionTitle)
                .foregroundStyle(Color(rgba: palette.textPrimary))

            Text(TarotStrings.guestModeCardSubtitle.resolve(store.locale))
                .tarotFont(.body)
                .foregroundStyle(Color(rgba: palette.textSecondary))

            Button {
                store.presentAuthOverlay()
            } label: {
                Label(TarotStrings.authWelcomeTitle.resolve(store.locale), systemImage: "person.crop.circle.badge.checkmark")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
            .accessibilityIdentifier("tarot.account.openAuth")
        }
        .padding(TarotSpacing.lg)
        .tarotGlassSurface(.elevated, cornerRadius: TarotRadius.lg)
    }
}

# TarotApple (星璃塔罗 · Aether Tarot) — Repository Guidelines

## Mandatory Engineering Rules

1. **Crash Safety (enforced by `ci/check_engineering_guards.sh` & `ci/check_crash_guards.sh`)**:
   - NEVER use `Dictionary(uniqueKeysWithValues:)` in `Apps/*/Sources` or `Packages/*/Sources`; always use `Dictionary(..., uniquingKeysWith: { _, latest in latest })`.
   - NEVER use `try!`, `as!`, `fatalError()`, `preconditionFailure()`, or `kCFBooleanTrue!` in production sources.
   - NEVER use unscoped `withAnimation(...repeatForever)` inside `Packages/` (prevents SwiftUI layout feedback loops).
   - Whenever referencing TCC-protected frameworks, ensure corresponding `NS*UsageDescription` keys exist in `Apps/iOS/Info.plist` and `Apps/macOS/Info.plist`.
   - Keep `Codable` models backward-compatible across TestFlight upgrades.

2. **Dormant Capabilities Contract (Invisible AI & Membership)**:
   - `TarotFeatureFlags.default` keeps `enableAIChat = false` and `enableMembership = false`.
   - When disabled, the UI MUST NOT render greyed-out buttons, "Coming Soon" badges, or VIP upgrade banners (`shouldShowAIConsultationEntry == false`, `shouldShowMembershipUI == false`).
   - All AI consultation (`TarotAIConsultationService`, `TarotAIPromptBuilder`) and Membership customization (`EntitlementEvaluating`, `BespokeCustomizationProfile`) ports live in `TarotKit` & `TarotCore` with full unit-test coverage, ready to activate via feature flags.

3. **Strict 4-Layer SwiftPM DAG & Hygiene**:
   - `TarotKit` and `TarotCore` MUST NOT import `SwiftUI`.
   - Never commit `.xcodeproj` (edit `project.yml` and run `ruby ci/generate_project.rb`), signing artifacts (`.p8`, `.p12`, `.mobileprovision`, `Config.xcconfig`), private IPs, or credentials.
   - Run `bash ci/run_all_tests.sh` before finishing any change and verify 100% pass.

# Aether Tarot (星璃塔罗) — Modular Architecture Guide

`tarot-apple` follows a **4-layer Swift 6 modular SwiftPM architecture** modeled after `happyclaw-apple`, engineered for parallel multi-developer collaboration, native **iOS 26 / macOS 26 Liquid Glass** aesthetics, trilingual localization (`简体中文` / `繁體中文` / `English`), and dormant-ready **AI Consultation & VIP Customization** extension ports.

## 1. Layer Architecture (Strict One-Way DAG)

```
Apps/iOS/Sources/TarotApp.swift           (Native iOS / iPadOS App Shell)
Apps/macOS/Sources/TarotMacApp.swift      (Native macOS Tahoe Window + MenuBarExtra + Settings)
        │
        ▼
Packages/TarotFeatures                    (@MainActor @Observable TarotAppStore + Root Shell + 5 Vertical Slices)
   ├── Shell/                             TarotRootView, FloatingGlassTabBar, TarotSettingsView
   ├── State/                             TarotAppStore (@MainActor @Observable)
   └── Features/
       ├── Sanctuary/                     Daily Oracle, Live Moon Phase, Spread Gallery
       ├── Ritual/                        4-Stage Interactive Ritual (Intention → Hold-Shuffle & Cut → 78-Card Fan → 3D Flip & Synthesis)
       ├── Compendium/                    78-Card Pokédex Collection, Search & Filter, Deep Card Study Sheet
       ├── Playground/                    Soul/Birth Tarot Calculator, Intuition Academy Quiz, Yes/No Polarity Oracle
       └── Journal/                       Saved Readings List, Reflection Notes, Mood Analytics
        │
        ├──────────────────────────────┬──────────────────────────────┐
        ▼                              ▼                              ▼
Packages/TarotDesignSystem     Packages/TarotCore             Packages/TarotKit
├── TarotDesignTokens          ├── TarotFeatureFlags          ├── TarotLocale (zh-CN / zh-TW / en)
│   (Celestial RGB + WCAG)     ├── TarotDeckCatalog (78 RWS)  ├── Domain Models (Card, Spread, Reading)
└── TarotDesignSystem          ├── TarotSpreadsRegistry (7)   ├── CSPRNG Shuffle & Cut Engine
    (Liquid Glass + 3D Card    ├── SpreadSynthesisEngine      ├── MoonPhase & BirthTarot Engine
     + Procedural Sacred Art)  ├── IntuitionQuizEngine        ├── AIConsultationPort (Dormant)
                               └── TarotPersistenceStore      └── MembershipEntitlementPort (Dormant)
```

## 2. Dormant Extension Architecture (Zero User Perception Until Enabled)

- **AI Dialogue & Deep Reading (`TarotKit/AIConsultationPort.swift`)**:
  - `TarotAIConsultationService` protocol + `TarotAIPromptBuilder` (injects spread positions, card orientations, elemental dignity, user topic/question, reader persona, and active locale) + `DormantNoOpAIService` & `HTTPTarotAIService`.
  - Controlled by `TarotFeatureFlags.enableAIChat` (`false` by default). When `false`, zero UI elements or placeholders appear.
- **Membership & Bespoke Customization (`TarotKit/MembershipEntitlementPort.swift`)**:
  - `MembershipTier` (`free`, `starlightPlus`, `aetherBespoke`), `TarotCapability`, `BespokeCustomizationProfile` (custom AI reader persona, crystal deck shader preset, bespoke spread slots), and `DefaultEntitlementService`.
  - Controlled by `TarotFeatureFlags.enableMembership` (`false` by default). When `false`, all core spreads/features are unlocked and zero VIP/paywall surfaces are rendered.

## 3. Local Verification & CI Parity

```bash
bash ci/run_all_tests.sh
ruby ci/generate_project.rb
```

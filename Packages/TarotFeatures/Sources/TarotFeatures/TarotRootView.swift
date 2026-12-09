import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Root view coordinating the 4 primary tabs, Liquid Glass top bar, floating tab bar, and interactive ritual modal.
public struct TarotRootView: View {
    @Bindable var store: TarotAppStore
    @Environment(\.tarotPalette) private var palette

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                topNavigationHeader
                    .padding(.horizontal, TarotSpacing.md)
                    .padding(.top, TarotSpacing.xs)
                    .padding(.bottom, TarotSpacing.xs)

                ZStack {
                    switch store.selectedTab {
                    case .sanctuary:
                        SanctuaryHomeView(store: store)
                    case .compendium:
                        CompendiumView(store: store)
                    case .playground:
                        AcademyPlaygroundView(store: store)
                    case .journal:
                        ReadingJournalView(store: store)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            if store.activeRitual == nil && !store.isShowingAuthOverlay && !store.isShowingAccountCenterOverlay {
                FloatingGlassTabBar(
                    selectedTab: $store.selectedTab,
                    locale: store.locale
                )
                .padding(.horizontal, TarotSpacing.lg)
                .padding(.bottom, TarotSpacing.sm)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            if store.activeRitual != nil {
                RitualExperienceView(store: store)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    .zIndex(10)
            }

            if store.isShowingAccountCenterOverlay {
                TarotAccountCenterOverlayView(store: store)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    .zIndex(15)
            }

            if store.isShowingAuthOverlay {
                TarotAuthOverlayView(store: store)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    .zIndex(20)
            }
        }
        .animation(.spring(response: 0.36, dampingFraction: 0.84), value: store.activeRitual != nil)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: store.isShowingAuthOverlay)
        .animation(.spring(response: 0.34, dampingFraction: 0.86), value: store.isShowingAccountCenterOverlay)
        .sheet(item: $store.inspectedCard) { card in
            TarotThemeContainer(preferences: store.preferences) {
                CardDetailSheetView(
                    card: card,
                    unlockRecord: store.collection.unlockedByCardId[card.id],
                    locale: store.locale
                )
            }
        }
        .sheet(isPresented: $store.isShowingSettingsSheet) {
            TarotThemeContainer(preferences: store.preferences) {
                TarotSettingsView(store: store)
            }
        }
    }

    private var topNavigationHeader: some View {
        let moon = store.currentMoonPhase

        return HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .tarotFont(.control, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Text(TarotStrings.appTitle.resolve(store.locale))
                        .tarotFont(.sectionTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                TarotStatusPill(
                    "\(moon.name.resolve(store.locale)) · \(moon.illuminationPercent)%",
                    tone: .gold,
                    showDot: true
                )
            }
            .fixedSize(horizontal: true, vertical: false)

            Spacer(minLength: 4)

            // Dormant Membership entry: strictly omitted from hierarchy when disabled (`shouldShowMembershipUI == false`)
            if store.shouldShowMembershipUI {
                Button {
                    store.isShowingSettingsSheet = true
                } label: {
                    TarotGlassBadge(
                        text: store.entitlementService.currentTier.localizedName.resolve(store.locale),
                        systemImage: "crown.fill"
                    )
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle())
                .accessibilityIdentifier("tarot.membership.entry")
            }

            // Account entry pill (Sign In when Guest; Account Center when Signed In)
            Button {
                store.handleTopAccountPillTap()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: store.currentAccount?.provider.systemImage ?? "person.crop.circle")
                        .tarotFont(.support, weight: .semibold)
                        .foregroundStyle(
                            store.isSignedIn
                                ? Color(rgba: palette.accentGold)
                                : Color(rgba: palette.textPrimary)
                        )
                    Text(
                        store.currentAccount.map { String($0.compactBadgeLabel.prefix(9)) }
                            ?? TarotStrings.loginPillGuestLabel.resolve(store.locale)
                    )
                    .tarotFont(.support, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityIdentifier("tarot.account.button")

            // Instant trilingual selector (简体中文 / 繁體中文 / English)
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
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
            }
            #if os(macOS)
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            #endif
            .accessibilityIdentifier("tarot.locale.switcher")

            Button {
                store.isShowingSettingsSheet = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .tarotFont(.control, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .frame(width: 38, height: 38)
                    .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityIdentifier("tarot.settings.button")
        }
    }
}

/// Floating Liquid Glass capsule navigation bar with a Beautiful UI gliding indicator pill (`GlideMenu`).
public struct FloatingGlassTabBar: View {
    @Binding var selectedTab: TarotRootTab
    let locale: TarotLocale

    @Namespace private var tabGlideNamespace
    @Environment(\.tarotPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(selectedTab: Binding<TarotRootTab>, locale: TarotLocale) {
        self._selectedTab = selectedTab
        self.locale = locale
    }

    public var body: some View {
        HStack(spacing: 6) {
            ForEach(TarotRootTab.allCases) { tab in
                let isSelected = (tab == selectedTab)
                Button {
                    if reduceMotion {
                        selectedTab = tab
                    } else {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            selectedTab = tab
                        }
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.systemImage)
                            .tarotFont(.control, weight: isSelected ? .semibold : .medium)
                        Text(tab.title.resolve(locale))
                            .tarotFont(.micro, weight: isSelected ? .semibold : .medium)
                            .lineLimit(1)
                            .minimumScaleFactor(0.82)
                    }
                    .foregroundStyle(
                        isSelected
                            ? Color(rgba: palette.accentGold)
                            : Color(rgba: palette.textMuted)
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background {
                        if isSelected {
                            Capsule(style: .continuous)
                                .fill(Color(rgba: palette.accentGold).opacity(0.15))
                                .overlay(
                                    Capsule(style: .continuous)
                                        .strokeBorder(
                                            Color(rgba: palette.accentGold).opacity(0.42),
                                            lineWidth: 0.9
                                        )
                                )
                                .shadow(color: Color.black.opacity(0.18), radius: 3, x: 0, y: 1)
                                .matchedGeometryEffect(id: "tarot.floating.tab.glide", in: tabGlideNamespace)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle(pressedScale: 0.96))
                .accessibilityIdentifier(tab.accessibilityId)
            }
        }
        .padding(6)
        .frame(maxWidth: 480)
        .tarotGlassSurface(.elevated, cornerRadius: TarotRadius.pill)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.floating.tabbar")
    }
}

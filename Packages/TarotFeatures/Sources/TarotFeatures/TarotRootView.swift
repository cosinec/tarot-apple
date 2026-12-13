import SwiftUI
#if os(iOS)
import UIKit
#endif
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Root view coordinating the 4 primary tabs, Liquid Glass top bar, floating tab bar, and interactive ritual modal.
public struct TarotRootView: View {
    @Bindable var store: TarotAppStore
    @Environment(\.tarotPalette) private var palette

    /// Unit-test snapshots render the selected tab directly: ImageRenderer can't draw the
    /// platform-backed TabView (it traps on macOS 27).
    private let usesNativeTabView: Bool

    public init(store: TarotAppStore) {
        self.store = store
        self.usesNativeTabView = true
    }

    init(store: TarotAppStore, usesNativeTabView: Bool) {
        self.store = store
        self.usesNativeTabView = usesNativeTabView
    }

    public var body: some View {
        let isModalOverlayPresented = (store.activeRitual != nil)
            || store.isShowingAuthOverlay
            || store.isShowingAccountCenterOverlay

        ZStack(alignment: .bottom) {
            // Native TabView, like HappyClaw: on iOS 26 the system draws the Liquid Glass tab bar itself,
            // samples the content behind it, scrubs with a finger and shrinks while scrolling down.
            tabs(isModalOverlayPresented: isModalOverlayPresented)

            if store.activeRitual != nil {
                RitualExperienceView(store: store)
                    .zIndex(10)
            }

            if store.isShowingAccountCenterOverlay {
                TarotAccountCenterOverlayView(store: store)
                    .zIndex(15)
            }

            if store.isShowingAuthOverlay {
                TarotAuthOverlayView(store: store)
                    .zIndex(20)
            }
        }
        .sheet(item: $store.inspectedCard) { card in
            TarotThemeContainer(preferences: store.preferences, isSheetPresentation: true) {
                CardDetailSheetView(
                    card: card,
                    unlockRecord: store.collection.unlockedByCardId[card.id],
                    locale: store.locale
                )
            }
        }
        .sheet(isPresented: $store.isShowingSettingsSheet) {
            TarotThemeContainer(preferences: store.preferences, isSheetPresentation: true) {
                TarotSettingsView(store: store)
            }
        }
    }

    @ViewBuilder
    private func tabs(isModalOverlayPresented: Bool) -> some View {
        if usesNativeTabView {
            TabView(selection: $store.selectedTab) {
                ForEach(TarotRootTab.allCases) { tab in
                    Tab(tab.title.resolve(store.locale), systemImage: tab.systemImage, value: tab) {
                        tabPage(tab, hidesTabBar: isModalOverlayPresented)
                    }
                }
            }
            .tarotTabBarMinimizesOnScrollDown()
            .tint(Color(rgba: palette.accentGold))
            .onChange(of: store.selectedTab) { _, _ in
                store.tabSelectionChanged()
            }
        } else {
            tabPage(store.selectedTab, hidesTabBar: isModalOverlayPresented)
        }
    }

    /// One tab: the shared top bar above that tab's content, on the starfield so the glass tab bar has
    /// real content to sample. The tab bar hides while the ritual or account overlays cover the screen.
    private func tabPage(_ tab: TarotRootTab, hidesTabBar: Bool) -> some View {
        VStack(spacing: 0) {
            topNavigationHeader
                .padding(.horizontal, TarotSpacing.md)
                .padding(.top, TarotSpacing.xs)
                .padding(.bottom, TarotSpacing.xs)

            Group {
                switch tab {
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
        .background {
            NebulaStarfieldBackground(palette: palette)
                .ignoresSafeArea()
        }
        .allowsHitTesting(!hidesTabBar)
        .accessibilityHidden(hidesTabBar)
        .tarotTabBarHidden(hidesTabBar)
    }

    private var topNavigationHeader: some View {
        HStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .tarotFont(.cardTitle, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.accentGold))
                Text(TarotStrings.appTitle.resolve(store.locale))
                    .tarotFont(.sectionTitle)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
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

private extension View {
    @ViewBuilder
    func tarotTabBarHidden(_ hidden: Bool) -> some View {
        #if os(iOS)
        self.toolbar(hidden ? .hidden : .visible, for: .tabBar)
        #else
        self
        #endif
    }

    /// iPhone on iOS 26: the tab bar shrinks while scrolling down. Older systems, iPad and macOS keep it.
    @ViewBuilder
    func tarotTabBarMinimizesOnScrollDown() -> some View {
        #if os(iOS) && compiler(>=6.2)
        if #available(iOS 26.0, *), UIDevice.current.userInterfaceIdiom == .phone {
            self.tabBarMinimizeBehavior(.onScrollDown)
        } else {
            self
        }
        #else
        self
        #endif
    }
}

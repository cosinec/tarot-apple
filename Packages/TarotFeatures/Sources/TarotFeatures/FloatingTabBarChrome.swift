import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

// MARK: - Scroll-driven chrome state (pure, unit-tested)

/// Scroll state of the floating tab bar, mirroring the hysteresis of HappyClaw's shell chrome:
/// - `expanded`: near the top, the bar shows in full.
/// - `compact`: scrolled past the top while moving down, the bar shrinks and hides its labels.
/// - `revealed`: scrolled past the top while moving up, the bar is back in full.
public enum TabBarChromeState: String, Sendable, Equatable {
    case expanded
    case compact
    case revealed
}

public struct TabBarScrollTracker: Sendable, Equatable {
    public enum Direction: Sendable, Equatable {
        case idle
        case up
        case down
    }

    /// Leave `expanded` only once scrolled past this many points...
    public static let compactEnterAt: CGFloat = 64
    /// ...and return to it only back within this many, so the edge doesn't flap.
    public static let compactExitBelow: CGFloat = 24
    /// A direction change counts only after this much travel against it.
    public static let directionThreshold: CGFloat = 6

    public private(set) var state: TabBarChromeState
    public private(set) var direction: Direction
    /// Furthest point reached in the current direction.
    public private(set) var anchor: CGFloat

    public init(offset: CGFloat = 0) {
        let clamped = max(0, offset)
        self.state = clamped > Self.compactEnterAt ? .compact : .expanded
        self.direction = .idle
        self.anchor = clamped
    }

    public var isCompact: Bool { state == .compact }

    /// Advances the tracker to a new scroll offset. Negative offsets (rubber-banding past the top)
    /// are clamped so the bounce doesn't read as a reversal.
    public mutating func step(to rawOffset: CGFloat) {
        let offset = max(0, rawOffset)

        // The anchor follows the scroll while it keeps going the same way, so a reversal is
        // measured from the turning point, not from the last frame.
        switch direction {
        case .idle:
            if abs(offset - anchor) >= Self.directionThreshold {
                direction = offset > anchor ? .down : .up
                anchor = offset
            }
        case .down:
            if offset > anchor {
                anchor = offset
            } else if anchor - offset >= Self.directionThreshold {
                direction = .up
                anchor = offset
            }
        case .up:
            if offset < anchor {
                anchor = offset
            } else if offset - anchor >= Self.directionThreshold {
                direction = .down
                anchor = offset
            }
        }

        if offset < Self.compactExitBelow {
            state = .expanded
        } else if state == .expanded {
            if offset > Self.compactEnterAt { state = .compact }
        } else if direction == .down {
            state = .compact
        } else if direction == .up {
            state = .revealed
        }
    }
}

// MARK: - Scrub geometry (pure, unit-tested)

/// Geometry of the equal-width tab slots, used to slide the selection lens under a finger.
public struct TabBarScrubGeometry: Sendable, Equatable {
    public let barWidth: CGFloat
    public let count: Int
    public let spacing: CGFloat

    public init(barWidth: CGFloat, count: Int, spacing: CGFloat) {
        self.barWidth = max(0, barWidth)
        self.count = max(0, count)
        self.spacing = max(0, spacing)
    }

    public var slotWidth: CGFloat {
        guard count > 0 else { return 0 }
        let totalSpacing = spacing * CGFloat(max(count - 1, 0))
        return max(0, (barWidth - totalSpacing) / CGFloat(count))
    }

    /// Leading x of the lens when it rests on `index`.
    public func restingOffset(for index: Int) -> CGFloat {
        guard count > 0 else { return 0 }
        let clampedIndex = min(max(index, 0), count - 1)
        return CGFloat(clampedIndex) * (slotWidth + spacing)
    }

    /// Leading x of the lens while it is centred under a finger at `x`, kept inside the bar.
    public func trackingOffset(forFingerX x: CGFloat) -> CGFloat {
        guard count > 0 else { return 0 }
        let maxOffset = max(0, barWidth - slotWidth)
        return min(max(x - slotWidth / 2, 0), maxOffset)
    }

    /// Tab under a finger at `x`; gaps between tabs split at their midpoint.
    public func index(forFingerX x: CGFloat) -> Int {
        guard count > 0, slotWidth > 0 else { return 0 }
        let raw = Int(((x + spacing / 2) / (slotWidth + spacing)).rounded(.down))
        return min(max(raw, 0), count - 1)
    }
}

// MARK: - Scroll reporting

private struct TabBarScrollTrackingModifier: ViewModifier {
    let store: TarotAppStore

    func body(content: Content) -> some View {
        content.onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentOffset.y + geometry.contentInsets.top
        } action: { _, newOffset in
            store.reportTabBarScroll(offset: newOffset)
        }
    }
}

extension View {
    /// Lets a primary tab's root `ScrollView` shrink the floating tab bar while reading downward.
    func tarotTabBarScrollTracking(_ store: TarotAppStore) -> some View {
        modifier(TabBarScrollTrackingModifier(store: store))
    }
}

// MARK: - Floating Liquid Glass tab bar

/// Floating Liquid Glass capsule navigation bar. A single selection lens slides between tabs; press and
/// drag across the bar to scrub the lens under your finger (selection ticks as it crosses each tab) and
/// release to switch. While a tab scrolls downward the bar shrinks and hides its labels.
public struct FloatingGlassTabBar: View {
    @Binding var selectedTab: TarotRootTab
    let locale: TarotLocale
    let isCompact: Bool

    @Environment(\.tarotPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    @State private var barWidth: CGFloat = 0
    /// Finger x while touching the bar; `nil` when idle.
    @State private var fingerX: CGFloat?
    /// True once the finger has travelled far enough to count as a scrub rather than a tap.
    @State private var isScrubbing = false

    private static let spacing: CGFloat = 6
    private static let inset: CGFloat = 6
    private static let scrubActivationDistance: CGFloat = 6

    public init(selectedTab: Binding<TarotRootTab>, locale: TarotLocale, isCompact: Bool = false) {
        self._selectedTab = selectedTab
        self.locale = locale
        self.isCompact = isCompact
    }

    public var body: some View {
        let tabs = TarotRootTab.allCases
        let geometry = TabBarScrubGeometry(barWidth: barWidth, count: tabs.count, spacing: Self.spacing)
        let selectedIndex = tabs.firstIndex(of: selectedTab) ?? 0
        let hoveredIndex = fingerX.map { geometry.index(forFingerX: $0) }
        let highlightedIndex = hoveredIndex ?? selectedIndex
        let lensOffset = (isScrubbing ? fingerX.map { geometry.trackingOffset(forFingerX: $0) } : nil)
            ?? geometry.restingOffset(for: selectedIndex)
        let showsLabels = !isCompact || fingerX != nil

        HStack(spacing: Self.spacing) {
            ForEach(Array(tabs.enumerated()), id: \.element) { index, tab in
                let isHighlighted = (index == highlightedIndex)
                let isPressed = (fingerX != nil && !isScrubbing && index == hoveredIndex)

                VStack(spacing: showsLabels ? 3 : 0) {
                    Image(systemName: tab.systemImage)
                        .tarotFont(.control, weight: isHighlighted ? .semibold : .medium)
                    if showsLabels {
                        Text(tab.title.resolve(locale))
                            .tarotFont(.micro, weight: isHighlighted ? .semibold : .medium)
                            .lineLimit(1)
                            .minimumScaleFactor(0.82)
                            .transition(.opacity.combined(with: .scale(scale: 0.8, anchor: .top)))
                    }
                }
                .foregroundStyle(
                    isHighlighted
                        ? Color(rgba: palette.accentGold)
                        : Color(rgba: palette.textMuted)
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, showsLabels ? 9 : 7)
                .contentShape(Rectangle())
                .scaleEffect(isPressed ? 0.94 : (isScrubbing && isHighlighted ? 1.12 : 1))
                .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: isPressed)
                .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.7), value: isScrubbing && isHighlighted)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(index == selectedIndex ? [.isButton, .isSelected] : .isButton)
                .accessibilityAction { selectedTab = tab }
                .accessibilityIdentifier(tab.accessibilityId)
            }
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { newWidth in
            barWidth = newWidth
        }
        .contentShape(Rectangle())
        .gesture(scrubGesture(geometry: geometry, tabs: tabs))
        .sensoryFeedback(.selection, trigger: hoveredIndex) { oldValue, newValue in
            oldValue != nil && newValue != nil && oldValue != newValue
        }
        .padding(Self.inset)
        .frame(maxWidth: 480)
        .background {
            GeometryReader { proxy in
                glassChrome(
                    size: proxy.size,
                    lensWidth: geometry.slotWidth,
                    lensOffset: lensOffset
                )
            }
            .allowsHitTesting(false)
        }
        .scaleEffect(isCompact && fingerX == nil ? 0.88 : 1, anchor: .bottom)
        .opacity(isCompact && fingerX == nil ? 0.9 : 1)
        .animation(reduceMotion ? nil : .spring(response: 0.34, dampingFraction: 0.86), value: showsLabels)
        .animation(reduceMotion ? nil : .spring(response: 0.34, dampingFraction: 0.86), value: isCompact)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.floating.tabbar")
    }

    /// Lens scale while a finger drags it: it lifts out of the bar like the system tab bar's droplet.
    private var lensScale: CGSize {
        isScrubbing ? CGSize(width: 1.16, height: 1.34) : CGSize(width: 1, height: 1)
    }

    /// Bar and selection lens. On iOS 26 both are real Liquid Glass shapes in one container, so the
    /// lens refracts what's behind it and melts into the bar as it slides; older systems get frosted material.
    @ViewBuilder
    private func glassChrome(size: CGSize, lensWidth: CGFloat, lensOffset: CGFloat) -> some View {
        let lensHeight = max(0, size.height - Self.inset * 2)
        let lensX = Self.inset + lensOffset
        let gold = Color(rgba: palette.accentGold)
        let lensAnimationValue = lensOffset
        if reduceTransparency {
            ZStack(alignment: .topLeading) {
                Capsule(style: .continuous).fill(Color(rgba: palette.opaqueFallbackSurface))
                Capsule(style: .continuous)
                    .fill(gold.opacity(0.2))
                    .frame(width: lensWidth, height: lensHeight)
                    .offset(x: lensX, y: Self.inset)
                    .animation(lensAnimation, value: lensAnimationValue)
            }
            .overlay(Capsule(style: .continuous).strokeBorder(gold.opacity(0.32), lineWidth: 1))
        } else {
            #if compiler(>=6.2)
            if #available(iOS 26.0, macOS 26.0, *) {
                GlassEffectContainer(spacing: 10) {
                    ZStack(alignment: .topLeading) {
                        Capsule(style: .continuous)
                            .fill(Color.clear)
                            .frame(width: size.width, height: size.height)
                            .glassEffect(.regular.tint(Color(rgba: palette.glassElevatedFill).opacity(0.35)), in: Capsule(style: .continuous))
                        Capsule(style: .continuous)
                            .fill(Color.clear)
                            .frame(width: lensWidth, height: lensHeight)
                            .glassEffect(
                                .regular.tint(gold.opacity(isScrubbing ? 0.10 : 0.22)).interactive(),
                                in: Capsule(style: .continuous)
                            )
                            .scaleEffect(lensScale)
                            .offset(x: lensX, y: Self.inset)
                            .animation(lensAnimation, value: lensAnimationValue)
                            .animation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.68), value: isScrubbing)
                    }
                }
                .shadow(color: Color.black.opacity(0.22), radius: 14, x: 0, y: 6)
            } else {
                frostedChrome(size: size, lensWidth: lensWidth, lensHeight: lensHeight, lensX: lensX)
            }
            #else
            frostedChrome(size: size, lensWidth: lensWidth, lensHeight: lensHeight, lensX: lensX)
            #endif
        }
    }

    /// iOS 18–25: frosted bar with a lighter frosted lens and a specular rim, lifted while scrubbing.
    private func frostedChrome(size: CGSize, lensWidth: CGFloat, lensHeight: CGFloat, lensX: CGFloat) -> some View {
        let gold = Color(rgba: palette.accentGold)
        return ZStack(alignment: .topLeading) {
            Capsule(style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(Capsule(style: .continuous).fill(Color(rgba: palette.glassElevatedFill).opacity(0.35)))
                .overlay(
                    Capsule(style: .continuous).strokeBorder(
                        LinearGradient(
                            colors: [Color(rgba: palette.glassSpecularTop).opacity(0.7), Color(rgba: palette.hairlineRing)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
                )
            Capsule(style: .continuous)
                .fill(.thinMaterial)
                .overlay(Capsule(style: .continuous).fill(gold.opacity(isScrubbing ? 0.10 : 0.16)))
                .overlay(
                    Capsule(style: .continuous).strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.55), gold.opacity(0.25)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
                )
                .shadow(color: Color.black.opacity(isScrubbing ? 0.3 : 0.12), radius: isScrubbing ? 10 : 3, x: 0, y: isScrubbing ? 4 : 1)
                .frame(width: lensWidth, height: lensHeight)
                .scaleEffect(lensScale)
                .offset(x: lensX, y: Self.inset)
                .animation(lensAnimation, value: lensX)
                .animation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.68), value: isScrubbing)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .shadow(color: Color.black.opacity(0.22), radius: 14, x: 0, y: 6)
    }

    /// While the finger drives the lens it follows 1:1; once released it settles with a soft spring.
    private var lensAnimation: Animation? {
        if reduceMotion { return nil }
        if isScrubbing { return .interactiveSpring(response: 0.16, dampingFraction: 0.86) }
        return .spring(response: 0.32, dampingFraction: 0.8)
    }

    /// One gesture handles both taps and scrubs, so the lens never fights a per-tab button.
    private func scrubGesture(geometry: TabBarScrubGeometry, tabs: [TarotRootTab]) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .onChanged { value in
                fingerX = value.location.x
                if !isScrubbing, abs(value.translation.width) >= Self.scrubActivationDistance {
                    isScrubbing = true
                }
            }
            .onEnded { value in
                // A press that slides vertically off the bar without scrubbing is a cancel, like a button.
                let cancelled = !isScrubbing && abs(value.translation.height) > 44
                let index = geometry.index(forFingerX: value.location.x)
                if !cancelled, tabs.indices.contains(index) {
                    selectedTab = tabs[index]
                }
                fingerX = nil
                isScrubbing = false
            }
    }
}

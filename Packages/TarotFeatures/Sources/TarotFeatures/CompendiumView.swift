import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Complete 78-Card Rider-Waite-Smith Compendium with suit filters, trilingual keyword search, and deep study sheet.
public struct CompendiumView: View {
    @Bindable var store: TarotAppStore
    @Environment(\.tarotPalette) private var palette

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some View {
        let unlockedCount = store.collection.unlockedByCardId.count
        let progressFraction = Double(unlockedCount) / 78.0

        return ScrollView {
            VStack(alignment: .leading, spacing: TarotSpacing.md) {
                // Relocated 78-Card Illumination Progress Strip (moved out of Home to its natural Compendium tab)
                HStack(spacing: 12) {
                    TarotProgressRing(
                        progress: progressFraction,
                        size: 28,
                        lineWidth: 2.8,
                        tint: palette.accentGold
                    )
                    VStack(alignment: .leading, spacing: 2) {
                        Text(TarotStrings.collectionProgressLabel.resolve(store.locale))
                            .tarotFont(.micro, weight: .semibold)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                        Text("\(unlockedCount) / 78")
                            .tarotFont(.cardTitle, design: .rounded, monospacedDigits: true)
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                    }
                    Spacer()
                    TarotStatusPill(
                        "\(Int((progressFraction * 100).rounded()))%",
                        tone: .gold,
                        showDot: false
                    )
                }
                .padding(.horizontal, TarotSpacing.md)
                .padding(.vertical, 11)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("tarot.compendium.progressHeader")

                // Search & Suit Filter Bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .tarotFont(.control, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    TextField(
                        TarotStrings.searchCardsPlaceholder.resolve(store.locale),
                        text: $store.compendiumSearchQuery
                    )
                    .textFieldStyle(.plain)
                    .tarotFont(.body)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .accessibilityIdentifier("tarot.compendium.searchField")

                    if !store.compendiumSearchQuery.isEmpty {
                        Button {
                            store.compendiumSearchQuery = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(Color(rgba: palette.textMuted))
                                .frame(width: 28, height: 28)
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        .accessibilityIdentifier("tarot.compendium.clearSearch")
                    }
                }
                .padding(TarotSpacing.sm)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        suitPill(suit: nil, label: TarotStrings.allSuitsFilter.resolve(store.locale))
                        ForEach(TarotSuit.allCases) { suit in
                            suitPill(suit: suit, label: suit.localizedName.resolve(store.locale))
                        }
                    }
                }

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 112), spacing: TarotSpacing.sm)],
                    spacing: TarotSpacing.md
                ) {
                    ForEach(store.filteredCompendiumCards) { card in
                        let unlock = store.collection.unlockedByCardId[card.id]
                        Button {
                            store.inspectedCard = card
                        } label: {
                            VStack(spacing: 6) {
                                ZStack(alignment: .topTrailing) {
                                    ProceduralTarotCardFaceView(
                                        card: card,
                                        orientation: .upright,
                                        locale: store.locale,
                                        compact: true
                                    )
                                    .aspectRatio(TarotMetrics.cardAspectRatio, contentMode: .fit)

                                    if let unlock {
                                        Text("×\(unlock.drawCount)")
                                            .tarotFont(.micro, weight: .bold, monospacedDigits: true)
                                            .foregroundStyle(Color(rgba: palette.canvasBottom))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Capsule().fill(Color(rgba: palette.accentGold)))
                                            .padding(6)
                                    }
                                }

                                Text(card.name.resolve(store.locale))
                                    .tarotFont(.support, weight: .semibold, design: .serif)
                                    .foregroundStyle(Color(rgba: palette.textPrimary))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.82)
                            }
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        .accessibilityIdentifier("tarot.compendium.card.\(card.id)")
                    }
                }
            }
            .padding(.horizontal, TarotSpacing.md)
            .padding(.top, TarotSpacing.xs)
            .padding(.bottom, 118)
            .frame(maxWidth: 1120)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .tarotTabBarScrollTracking(store)
    }

    private func suitPill(suit: TarotSuit?, label: String) -> some View {
        let selected = store.compendiumSuitFilter == suit
        let idSuffix = suit?.rawValue ?? "all"

        return Button {
            store.compendiumSuitFilter = suit
        } label: {
            Text(label)
                .tarotFont(.control, weight: .semibold)
                .foregroundStyle(selected ? Color(rgba: palette.canvasBottom) : Color(rgba: palette.textPrimary))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(selected ? Color(rgba: palette.accentGold) : Color.white.opacity(0.08))
                )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("tarot.compendium.suit.\(idSuffix)")
    }
}

/// Deep 5-dimension Tarot card archetype study modal with Upright/Reversed toggle.
public struct CardDetailSheetView: View {
    public let card: TarotCard
    public let unlockRecord: CardUnlockRecord?
    public let locale: TarotLocale

    @State private var previewOrientation: CardOrientation = .upright
    @Environment(\.dismiss) private var dismiss
    @Environment(\.tarotPalette) private var palette

    public init(card: TarotCard, unlockRecord: CardUnlockRecord?, locale: TarotLocale) {
        self.card = card
        self.unlockRecord = unlockRecord
        self.locale = locale
    }

    public var body: some View {
        let meaning = card.meaning(for: previewOrientation)
        let keywords = card.keywords(for: previewOrientation).resolve(locale)

        ScrollView {
            VStack(spacing: TarotSpacing.lg) {
                HStack {
                    TarotGlassBadge(
                        text: "\(card.suit.localizedName.resolve(locale)) · \(card.roman)",
                        systemImage: card.element.symbolName,
                        tint: palette.elementTint(for: card.element)
                    )
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .tarotFont(.heroTitle)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .frame(width: 38, height: 38)
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityIdentifier("tarot.cardDetail.close")
                }

                Button {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                        previewOrientation = (previewOrientation == .upright) ? .reversed : .upright
                    }
                } label: {
                    ProceduralTarotCardFaceView(
                        card: card,
                        orientation: previewOrientation,
                        locale: locale,
                        compact: false
                    )
                    .frame(width: 190, height: 314)
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle())

                // Upright / Reversed Beautiful UI gliding segmented switcher
                TarotGlideSegmentedControl(
                    segments: CardOrientation.allCases.map { orient in
                        TarotGlideSegmentedControl.Segment(
                            value: orient,
                            label: orient.localizedName.resolve(locale),
                            systemImage: orient == .upright ? "arrow.up.circle" : "arrow.down.circle"
                        )
                    },
                    selection: $previewOrientation
                )
                .frame(maxWidth: 300)

                VStack(spacing: 6) {
                    Text(card.name.resolve(locale))
                        .tarotFont(.heroTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                    Text("\(card.element.localizedName.resolve(locale)) · \(card.astrology.resolve(locale))")
                        .tarotFont(.body, weight: .medium)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                }

                HStack(spacing: 8) {
                    ForEach(keywords, id: \.self) { kw in
                        TarotGlassBadge(text: kw, tint: palette.elementTint(for: card.element))
                    }
                }

                // 5 Dimensions
                VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                    dimensionBlock(icon: "sparkles", title: ReadingTopic.general.localizedName.resolve(locale), body: meaning.summary.resolve(locale))
                    dimensionBlock(icon: "heart.fill", title: ReadingTopic.love.localizedName.resolve(locale), body: meaning.love.resolve(locale))
                    dimensionBlock(icon: "briefcase.fill", title: ReadingTopic.career.localizedName.resolve(locale), body: meaning.career.resolve(locale))
                    dimensionBlock(icon: "diamond.fill", title: ReadingTopic.wealth.localizedName.resolve(locale), body: meaning.wealth.resolve(locale))
                    dimensionBlock(icon: "moon.stars.fill", title: TarotStrings.actionAdviceTitle.resolve(locale), body: meaning.advice.resolve(locale))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(TarotStrings.affirmationTitle.resolve(locale))
                        .tarotFont(.support, weight: .bold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Text("“\(card.affirmation.resolve(locale))”")
                        .tarotFont(.leadBody, design: .serif, italic: true)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                }
                .padding(TarotSpacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .tarotGlassSurface(.hero, cornerRadius: TarotRadius.md)
            }
            .padding(TarotSpacing.lg)
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
    }

    private func dimensionBlock(icon: String, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Label(title, systemImage: icon)
                .tarotFont(.control, weight: .bold)
                .foregroundStyle(Color(rgba: palette.accentGold))
            Text(body)
                .tarotFont(.body)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(TarotSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
    }
}

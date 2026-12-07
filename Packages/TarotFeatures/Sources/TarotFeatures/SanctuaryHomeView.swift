import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Sanctuary landing dashboard featuring the Daily Oracle hero, Lunar guidance, and all 7 mainstream spreads.
public struct SanctuaryHomeView: View {
    @Bindable var store: TarotAppStore
    @State private var quickTopic: ReadingTopic = .general
    @Environment(\.tarotPalette) private var palette

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TarotSpacing.lg) {
                dailyOracleHeroCard

                statsAndMoonBanner

                topicSelectorStrip

                VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                    Text(TarotStrings.spreadsSectionTitle.resolve(store.locale))
                        .font(.system(.headline, design: .serif).weight(.bold))
                        .foregroundStyle(Color(rgba: palette.textPrimary))

                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 270), spacing: TarotSpacing.md)],
                        spacing: TarotSpacing.md
                    ) {
                        ForEach(store.spreads) { spread in
                            SpreadGlassCard(
                                spread: spread,
                                locale: store.locale
                            ) {
                                store.startRitual(spread: spread, topic: quickTopic)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, TarotSpacing.md)
            .padding(.top, TarotSpacing.xs)
            .padding(.bottom, 110)
            .frame(maxWidth: 1120)
            .frame(maxWidth: .infinity)
        }
    }

    private var dailyOracleHeroCard: some View {
        let todayRecord = store.todayDailyReading
        let todayCard: TarotCard? = todayRecord?.drawnCards.first.flatMap { TarotDeckCatalog.card(id: $0.cardId) }
        let todayOrientation = todayRecord?.drawnCards.first?.orientation ?? .upright

        return HStack(spacing: TarotSpacing.md) {
            VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                TarotStatusPill(
                    todayCard != nil
                        ? TarotStrings.dailyDrawnBadge.resolve(store.locale)
                        : TarotStrings.appSubtitle.resolve(store.locale),
                    tone: todayCard != nil ? .positive : .gold,
                    showDot: true
                )

                if let todayCard, let todayRecord {
                    Text("\(todayCard.name.resolve(store.locale)) · \(todayOrientation.localizedName.resolve(store.locale))")
                        .font(.system(.title2, design: .serif).weight(.bold))
                        .foregroundStyle(Color(rgba: palette.textPrimary))

                    Text(todayRecord.synthesis.actionGuidance.resolve(store.locale))
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .lineLimit(3)

                    Button {
                        store.inspectedCard = todayCard
                    } label: {
                        Label(
                            todayCard.affirmation.resolve(store.locale),
                            systemImage: "sparkle.magnifyingglass"
                        )
                    }
                    .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: false))
                } else {
                    Text(TarotSpreadsRegistry.dailySpread.name.resolve(store.locale))
                        .font(.system(.title2, design: .serif).weight(.bold))
                        .foregroundStyle(Color(rgba: palette.textPrimary))

                    Text(TarotSpreadsRegistry.dailySpread.description.resolve(store.locale))
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .fixedSize(horizontal: false, vertical: true)

                    Button {
                        store.startDailyQuickDraw()
                    } label: {
                        Label(
                            TarotStrings.dailyDrawTitle.resolve(store.locale),
                            systemImage: "wand.and.stars"
                        )
                    }
                    .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
                    .accessibilityIdentifier("tarot.daily.quickdraw")
                }
            }

            Spacer(minLength: 8)

            Group {
                if let todayCard {
                    ProceduralTarotCardFaceView(
                        card: todayCard,
                        orientation: todayOrientation,
                        locale: store.locale,
                        compact: true
                    )
                    .onTapGesture {
                        store.inspectedCard = todayCard
                    }
                } else {
                    TarotCardBackView(compact: true, isHighlighted: true)
                        .onTapGesture {
                            store.startDailyQuickDraw()
                        }
                }
            }
            .frame(width: 96, height: 158)
        }
        .padding(TarotSpacing.lg)
        .tarotGlassSurface(.hero, cornerRadius: TarotRadius.lg)
    }

    private var statsAndMoonBanner: some View {
        let moon = store.currentMoonPhase
        let unlockedCount = store.collection.unlockedByCardId.count
        let progressFraction = Double(unlockedCount) / 78.0

        return VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            HStack(spacing: TarotSpacing.sm) {
                HStack(spacing: 10) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(TarotStrings.streakLabel.resolve(store.locale))
                            .font(.caption2)
                            .foregroundStyle(Color(rgba: palette.textMuted))
                        Text("\(store.collection.dailyStreak)")
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                    }
                    Spacer(minLength: 4)
                    TarotSignalMeter(
                        filledBars: min(3, max(1, store.collection.dailyStreak)),
                        totalBars: 3,
                        tint: palette.accentGold
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(TarotSpacing.sm)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.sm)

                HStack(spacing: 10) {
                    TarotProgressRing(
                        progress: progressFraction,
                        size: 24,
                        lineWidth: 2.6,
                        tint: palette.accentSecondary
                    )
                    VStack(alignment: .leading, spacing: 1) {
                        Text(TarotStrings.collectionProgressLabel.resolve(store.locale))
                            .font(.caption2)
                            .foregroundStyle(Color(rgba: palette.textMuted))
                        Text("\(unlockedCount) / 78")
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(TarotSpacing.sm)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.sm)
            }

            HStack(spacing: 10) {
                Image(systemName: "moon.stars.fill")
                    .font(.title3)
                    .foregroundStyle(Color(rgba: palette.accentGold))
                Text(moon.ritualGuidance.resolve(store.locale))
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.textSecondary))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(TarotSpacing.sm)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.sm)
        }
    }

    private var topicSelectorStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ReadingTopic.allCases) { topic in
                    let selected = (topic == quickTopic)
                    Button {
                        quickTopic = topic
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: topic.systemImage)
                                .font(.caption)
                            Text(topic.localizedName.resolve(store.locale))
                                .font(.system(.caption, design: .rounded).weight(.semibold))
                        }
                        .foregroundStyle(
                            selected
                                ? Color(rgba: palette.canvasBottom)
                                : Color(rgba: palette.textPrimary)
                        )
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background {
                            if selected {
                                Capsule(style: .continuous)
                                    .fill(Color(rgba: palette.accentGold))
                            } else {
                                Capsule(style: .continuous)
                                    .fill(.ultraThinMaterial)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct SpreadGlassCard: View {
    let spread: TarotSpread
    let locale: TarotLocale
    let action: () -> Void

    @Environment(\.tarotPalette) private var palette

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                HStack(alignment: .top) {
                    Image(systemName: spread.systemImage)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .frame(width: 38, height: 38)
                        .background(
                            Circle()
                                .fill(Color(rgba: palette.accentGold).opacity(0.14))
                        )

                    Spacer()

                    SpreadMiniConstellationPreview(positions: spread.positions)
                        .frame(width: 54, height: 38)
                }

                Text(spread.name.resolve(locale))
                    .font(.system(.headline, design: .serif).weight(.bold))
                    .foregroundStyle(Color(rgba: palette.textPrimary))

                Text(spread.tagline.resolve(locale))
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 4)

                HStack(spacing: 8) {
                    TarotSignalMeter(
                        filledBars: spread.difficulty.signalBars,
                        totalBars: 3,
                        tint: palette.accentSecondary
                    )
                    TarotStatusPill(
                        spread.difficulty.localizedName.resolve(locale),
                        tone: .accent,
                        showDot: false
                    )
                    Text("~\(spread.estimatedMinutes) min")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(Color(rgba: palette.textMuted))
                    Spacer()
                    Image(systemName: "arrow.up.right.circle.fill")
                        .foregroundStyle(Color(rgba: palette.accentGold))
                }
            }
            .padding(TarotSpacing.md)
            .frame(maxWidth: .infinity, minHeight: 168, alignment: .topLeading)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("tarot.spread.\(spread.id.rawValue)")
    }
}

private struct SpreadMiniConstellationPreview: View {
    let positions: [SpreadPosition]
    @Environment(\.tarotPalette) private var palette

    var body: some View {
        Canvas { context, size in
            let gold = Color(rgba: palette.accentGold)
            for pos in positions {
                let x = CGFloat(pos.normalizedX) * (size.width - 8) + 4
                let y = CGFloat(pos.normalizedY) * (size.height - 8) + 4
                let rect = CGRect(x: x - 2.4, y: y - 3.4, width: 4.8, height: 6.8)
                context.fill(Path(roundedRect: rect, cornerRadius: 1.2), with: .color(gold.opacity(0.82)))
            }
        }
    }
}

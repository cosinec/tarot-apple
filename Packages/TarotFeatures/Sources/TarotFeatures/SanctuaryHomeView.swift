import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Streamlined, calm question-first home screen: focused Question Card + compact Daily Oracle + 1-line shortcut to Classic Spreads.
public struct SanctuaryHomeView: View {
    @Bindable var store: TarotAppStore
    @FocusState private var isQuestionFieldFocused: Bool
    @Environment(\.tarotPalette) private var palette
    @Environment(\.tarotFontScale) private var fontScale

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TarotSpacing.md) {
                questionDivinationHeroConsole

                dailyOracleCompactCard

                exploreClassicSpreadsShortcut
            }
            .padding(.horizontal, TarotSpacing.md)
            .padding(.top, TarotSpacing.xs)
            .padding(.bottom, 112)
            .frame(maxWidth: 820)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: - 1. Primary Hero: Streamlined Above-the-Fold Question & Deck Console

    private var questionDivinationHeroConsole: some View {
        let plan = store.homeSmartPlan
        let topic = store.homeSelectedTopic
        let hasQuestionText = !store.homeQuestionText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty

        return VStack(alignment: .leading, spacing: 11) {
            // Calm 2-line Header: Core Title + Live Topic Scope Whisper
            VStack(alignment: .leading, spacing: 3) {
                Text(TarotStrings.questionConsoleTitle.resolve(store.locale))
                    .tarotFont(.sectionTitle)
                    .foregroundStyle(Color(rgba: palette.textPrimary))

                HStack(spacing: 6) {
                    Image(systemName: topic.systemImage)
                        .tarotFont(.micro, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Text(topic.beginnerSubtitle.resolve(store.locale))
                        .tarotFont(.support)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel(topic.beginnerSubtitle.resolve(store.locale))
                .accessibilityIdentifier("tarot.home.topicSubtitle")
            }

            // Topic Grid (3x2 on CJK standard, 2x3 on English / Extra Large)
            LazyVGrid(
                columns: (fontScale == .extraLarge || store.locale == .en)
                    ? [
                        GridItem(.flexible(), spacing: 7),
                        GridItem(.flexible(), spacing: 7),
                    ]
                    : [
                        GridItem(.flexible(), spacing: 7),
                        GridItem(.flexible(), spacing: 7),
                        GridItem(.flexible(), spacing: 7),
                    ],
                spacing: 7
            ) {
                ForEach(ReadingTopic.allCases) { item in
                    topicTileButton(for: item)
                }
            }

            // Question Input Field with Inline Clear / Keyboard Dismiss
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top, spacing: 8) {
                    TextField(
                        topic.questionInputPlaceholder.resolve(store.locale),
                        text: $store.homeQuestionText,
                        axis: .vertical
                    )
                    .lineLimit(2...3)
                    .focused($isQuestionFieldFocused)
                    .textFieldStyle(.plain)
                    .tarotFont(.body)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .accessibilityIdentifier("tarot.home.questionField")

                    if hasQuestionText {
                        Button {
                            store.homeQuestionText = ""
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "xmark.circle.fill")
                                Text(TarotStrings.clearQuestionLabel.resolve(store.locale))
                            }
                            .tarotFont(.micro, weight: .semibold)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(Color.white.opacity(0.08))
                            )
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        .accessibilityIdentifier("tarot.home.clearQuestion")
                    }
                }

                if isQuestionFieldFocused {
                    HStack {
                        Spacer()
                        Button {
                            isQuestionFieldFocused = false
                        } label: {
                            Label(
                                TarotStrings.keyboardDoneButton.resolve(store.locale),
                                systemImage: "keyboard.chevron.compact.down"
                            )
                            .tarotFont(.micro, weight: .semibold)
                            .foregroundStyle(Color(rgba: palette.accentGold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(Color(rgba: palette.accentGold).opacity(0.14))
                            )
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        .accessibilityIdentifier("tarot.home.dismissKeyboard")
                    }
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                    .fill(Color(rgba: palette.insetFieldFill))
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                            .strokeBorder(
                                isQuestionFieldFocused
                                    ? Color(rgba: palette.accentGold).opacity(0.65)
                                    : Color(rgba: palette.hairlineRing),
                                lineWidth: isQuestionFieldFocused ? 1.3 : 1.0
                            )
                    )
            )

            // Compact 2x2 Inspiration Prompt Grid (Saves ~135pt vertical height so Deck & CTA stay above the fold)
            VStack(alignment: .leading, spacing: 5) {
                Text(TarotStrings.inspirationQuickPickLabel.resolve(store.locale))
                    .tarotFont(.micro, weight: .medium)
                    .foregroundStyle(Color(rgba: palette.textMuted))

                LazyVGrid(
                    columns: fontScale == .extraLarge
                        ? [GridItem(.flexible(), spacing: 6)]
                        : [
                            GridItem(.flexible(), spacing: 6),
                            GridItem(.flexible(), spacing: 6),
                        ],
                    spacing: 6
                ) {
                    ForEach(store.homePresetQuestions) { preset in
                        presetQuestionRow(preset)
                    }
                }
            }

            // Above-the-Fold 4-Deck Visual Card-Back Showcase Selector
            inlineDeckShowcaseSelector

            // Compact Reading Depth Selector
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(TarotStrings.compactDepthLabel.resolve(store.locale))
                        .tarotFont(.micro, weight: .medium)
                        .foregroundStyle(Color(rgba: palette.textMuted))

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "wand.and.stars")
                            .tarotFont(.micro, weight: .semibold)
                        Text(
                            store.homePreferredDepth == nil
                                ? "\(TarotStrings.autoRecommendedBadge.resolve(store.locale)) · \(plan.effectiveDepth.cardCountLabel.resolve(store.locale))"
                                : plan.spread.name.resolve(store.locale)
                        )
                        .tarotFont(.micro, weight: .medium)
                        .lineLimit(1)
                    }
                    .foregroundStyle(Color(rgba: palette.accentGold))
                    .accessibilityIdentifier("tarot.home.matchReason")
                }

                if fontScale == .extraLarge || store.locale == .en {
                    VStack(spacing: 6) {
                        ForEach(ReadingDepthMode.allCases) { depth in
                            depthChipButton(depth: depth, plan: plan)
                        }
                    }
                } else {
                    HStack(spacing: 7) {
                        ForEach(ReadingDepthMode.allCases) { depth in
                            depthChipButton(depth: depth, plan: plan)
                        }
                    }
                }
            }

            // Single Primary Luminous Gold CTA
            Button {
                isQuestionFieldFocused = false
                store.startQuestionReading()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                    Text(TarotStrings.startQuestionDrawButton.resolve(store.locale))
                    Image(systemName: "arrow.right")
                        .tarotFont(.support, weight: .bold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 2)
            }
            .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
            .accessibilityIdentifier("tarot.home.startQuestionDraw")
        }
        .padding(14)
        .tarotGlassSurface(.hero, cornerRadius: TarotRadius.lg)
        .animation(.spring(response: 0.26, dampingFraction: 0.86), value: store.homeSelectedTopic)
    }

    private func topicTileButton(for topic: ReadingTopic) -> some View {
        let isSelected = (store.homeSelectedTopic == topic)

        return Button {
            isQuestionFieldFocused = false
            store.selectHomeTopic(topic)
        } label: {
            HStack(spacing: 5) {
                Image(systemName: topic.systemImage)
                    .tarotFont(.support, weight: .semibold)
                    .foregroundStyle(
                        isSelected
                            ? Color(rgba: palette.accentGold)
                            : Color(rgba: palette.textSecondary)
                    )
                Text(topic.localizedName.resolve(store.locale))
                    .tarotFont(.control, weight: isSelected ? .bold : .medium)
                    .lineLimit(1)
                    .allowsTightening(true)
                    .minimumScaleFactor(0.75)
                    .foregroundStyle(
                        isSelected
                            ? Color(rgba: palette.textPrimary)
                            : Color(rgba: palette.textSecondary)
                    )
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 6)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                    .fill(
                        isSelected
                            ? Color(rgba: palette.accentGold).opacity(0.18)
                            : Color.white.opacity(0.05)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                            .strokeBorder(
                                isSelected
                                    ? Color(rgba: palette.accentGold).opacity(0.82)
                                    : Color(rgba: palette.hairlineRing),
                                lineWidth: isSelected ? 1.35 : 0.9
                            )
                    )
            )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("tarot.home.topic.\(topic.rawValue)")
    }

    private func presetQuestionRow(_ preset: PresetQuestionTemplate) -> some View {
        let resolvedText = preset.question.resolve(store.locale)
        let isChosen = store.homeQuestionText.trimmingCharacters(in: .whitespacesAndNewlines) == resolvedText

        return Button {
            isQuestionFieldFocused = false
            store.selectHomePresetQuestion(preset)
        } label: {
            HStack(alignment: .top, spacing: 6) {
                Image(systemName: isChosen ? "checkmark.circle.fill" : "sparkle")
                    .tarotFont(.micro, weight: .semibold)
                    .foregroundStyle(
                        isChosen
                            ? Color(rgba: palette.accentGold)
                            : Color(rgba: palette.accentGold).opacity(0.68)
                    )
                    .padding(.top, 2)

                Text(resolvedText)
                    .tarotFont(.micro, weight: isChosen ? .semibold : .regular)
                    .foregroundStyle(
                        isChosen
                            ? Color(rgba: palette.textPrimary)
                            : Color(rgba: palette.textSecondary)
                    )
                    .lineLimit(fontScale == .extraLarge ? 4 : 2)
                    .minimumScaleFactor(0.86)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                    .fill(isChosen ? Color(rgba: palette.accentGold).opacity(0.15) : Color.white.opacity(0.035))
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                            .strokeBorder(
                                isChosen
                                    ? Color(rgba: palette.accentGold).opacity(0.65)
                                    : Color(rgba: palette.hairlineRing).opacity(0.8),
                                lineWidth: isChosen ? 1.2 : 0.8
                            )
                    )
            )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .accessibilityIdentifier("tarot.home.preset.\(preset.id)")
    }

    private var inlineDeckShowcaseSelector: some View {
        let activeEdition = store.preferences.deckEdition

        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "rectangle.portrait.on.rectangle.portrait.angled.fill")
                    .tarotFont(.micro, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.accentGold))
                Text(TarotStrings.homeInlineDeckLabel.resolve(store.locale))
                    .tarotFont(.micro, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.textPrimary))

                Spacer(minLength: 4)

                Text("\(activeEdition.shortName.resolve(store.locale)) · \(activeEdition.traditionBadge.resolve(store.locale))")
                    .tarotFont(.micro, weight: .medium)
                    .foregroundStyle(Color(rgba: palette.accentGold))
                    .lineLimit(1)
            }

            LazyVGrid(
                columns: fontScale == .extraLarge
                    ? [
                        GridItem(.flexible(), spacing: 7),
                        GridItem(.flexible(), spacing: 7),
                    ]
                    : [
                        GridItem(.flexible(), spacing: 7),
                        GridItem(.flexible(), spacing: 7),
                        GridItem(.flexible(), spacing: 7),
                        GridItem(.flexible(), spacing: 7),
                    ],
                spacing: 7
            ) {
                ForEach(TarotDeckEdition.allCases) { edition in
                    let isSelected = (activeEdition == edition)
                    Button {
                        isQuestionFieldFocused = false
                        store.setDeckEdition(edition)
                    } label: {
                        VStack(spacing: 5) {
                            ZStack(alignment: .topTrailing) {
                                TarotCardBackView(
                                    compact: true,
                                    isHighlighted: isSelected,
                                    edition: edition
                                )
                                .frame(width: 30, height: 48)
                                .shadow(
                                    color: isSelected
                                        ? Color(rgba: palette.accentGold).opacity(0.38)
                                        : Color.black.opacity(0.22),
                                    radius: isSelected ? 6 : 2,
                                    y: 1
                                )

                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundStyle(Color(rgba: palette.accentGold))
                                        .background(
                                            Circle()
                                                .fill(Color(rgba: palette.canvasBottom))
                                                .padding(1)
                                        )
                                        .offset(x: 4, y: -3)
                                }
                            }

                            Text(edition.shortName.resolve(store.locale))
                                .tarotFont(.micro, weight: isSelected ? .bold : .medium)
                                .lineLimit(1)
                                .allowsTightening(true)
                                .minimumScaleFactor(0.74)
                                .foregroundStyle(
                                    isSelected
                                        ? Color(rgba: palette.textPrimary)
                                        : Color(rgba: palette.textSecondary)
                                )
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 7)
                        .background(
                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                .fill(
                                    isSelected
                                        ? Color(rgba: palette.accentGold).opacity(0.17)
                                        : Color.white.opacity(0.038)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                        .strokeBorder(
                                            isSelected
                                                ? Color(rgba: palette.accentGold).opacity(0.88)
                                                : Color(rgba: palette.hairlineRing),
                                            lineWidth: isSelected ? 1.35 : 0.85
                                        )
                                )
                        )
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .accessibilityIdentifier("tarot.home.deck.\(edition.rawValue)")
                }
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                .fill(Color.white.opacity(0.028))
                .overlay(
                    RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                        .strokeBorder(Color(rgba: palette.hairlineRing).opacity(0.85), lineWidth: 0.9)
                )
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.home.deckSwitcher")
    }

    private func depthChipButton(depth: ReadingDepthMode, plan: SmartReadingPlan) -> some View {
        let isActive = (plan.effectiveDepth == depth)
        let isAutoRecommended = (plan.recommendedDepth == depth)

        return Button {
            isQuestionFieldFocused = false
            if store.homePreferredDepth == depth {
                store.selectHomeDepth(nil)
            } else {
                store.selectHomeDepth(depth)
            }
        } label: {
            HStack(spacing: 4) {
                if isAutoRecommended {
                    Image(systemName: "sparkle")
                        .tarotFont(.micro, weight: .bold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                }
                Text(depth.cardCountLabel.resolve(store.locale))
                    .tarotFont(.support, weight: isActive ? .semibold : .medium)
                    .lineLimit(1)
                    .allowsTightening(true)
                    .minimumScaleFactor(0.72)
                    .foregroundStyle(
                        isActive
                            ? Color(rgba: palette.textPrimary)
                            : Color(rgba: palette.textSecondary)
                    )
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 6)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                    .fill(
                        isActive
                            ? Color(rgba: palette.accentGold).opacity(0.18)
                            : Color.white.opacity(0.04)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                            .strokeBorder(
                                isActive
                                    ? Color(rgba: palette.accentGold).opacity(0.82)
                                    : Color(rgba: palette.hairlineRing),
                                lineWidth: isActive ? 1.3 : 0.9
                            )
                    )
            )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityAddTraits(isActive ? .isSelected : [])
        .accessibilityIdentifier("tarot.home.depth.\(depth.rawValue)")
    }

    // MARK: - 2. Compact Daily Oracle Strip

    private var dailyOracleCompactCard: some View {
        let todayRecord = store.todayDailyReading
        let todayCard: TarotCard? = todayRecord?.drawnCards.first.flatMap { TarotDeckCatalog.card(id: $0.cardId) }
        let todayOrientation = todayRecord?.drawnCards.first?.orientation ?? .upright
        let resolvedAnswer = todayRecord.map { SpreadSynthesisEngine.resolveQuestionAnswer(for: $0) }

        return HStack(spacing: TarotSpacing.md) {
            VStack(alignment: .leading, spacing: 6) {
                TarotStatusPill(
                    todayCard != nil
                        ? TarotStrings.dailyDrawnBadge.resolve(store.locale)
                        : TarotSpreadsRegistry.dailySpread.name.resolve(store.locale),
                    tone: todayCard != nil ? .positive : .accent,
                    showDot: true
                )

                if let todayCard, let resolvedAnswer {
                    Text("\(todayCard.name.resolve(store.locale)) · \(todayOrientation.localizedName.resolve(store.locale))")
                        .tarotFont(.cardTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))

                    Text(resolvedAnswer.directAnswer.resolve(store.locale))
                        .tarotFont(.support)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .lineLimit(2)
                } else {
                    Text(TarotSpreadsRegistry.dailySpread.tagline.resolve(store.locale))
                        .tarotFont(.cardTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))

                    Button {
                        isQuestionFieldFocused = false
                        store.startDailyQuickDraw()
                    } label: {
                        Label(
                            TarotStrings.dailyDrawTitle.resolve(store.locale),
                            systemImage: "sun.max.fill"
                        )
                    }
                    .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: false))
                    .accessibilityIdentifier("tarot.daily.quickdraw")
                }
            }

            Spacer(minLength: 8)

            Button {
                isQuestionFieldFocused = false
                if let todayCard {
                    store.inspectedCard = todayCard
                } else {
                    store.startDailyQuickDraw()
                }
            } label: {
                Group {
                    if let todayCard {
                        ProceduralTarotCardFaceView(
                            card: todayCard,
                            orientation: todayOrientation,
                            locale: store.locale,
                            compact: true
                        )
                    } else {
                        TarotCardBackView(compact: true, isHighlighted: false)
                    }
                }
                .frame(width: 64, height: 106)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.lg)
    }

    // MARK: - 3. Subtle One-Line Shortcut to Classic Spreads in Explore

    private var exploreClassicSpreadsShortcut: some View {
        Button {
            isQuestionFieldFocused = false
            store.openClassicSpreadsInPlayground()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "moon.stars.fill")
                    .tarotFont(.support, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.accentGold))
                Text(TarotStrings.exploreClassicSpreadsPrompt.resolve(store.locale))
                    .tarotFont(.support, weight: .medium)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                Spacer()
                Image(systemName: "chevron.right")
                    .tarotFont(.micro, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.textMuted))
            }
            .padding(.horizontal, TarotSpacing.md)
            .padding(.vertical, 12)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityIdentifier("tarot.home.exploreSpreadsLink")
    }
}

struct SpreadGlassCard: View {
    let spread: TarotSpread
    let isTopTopicMatch: Bool
    let locale: TarotLocale
    let action: () -> Void

    @Environment(\.tarotPalette) private var palette

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                HStack(alignment: .top) {
                    Image(systemName: spread.systemImage)
                        .tarotFont(.sectionTitle, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .frame(width: 38, height: 38)
                        .background(
                            Circle()
                                .fill(Color(rgba: palette.accentGold).opacity(0.14))
                        )

                    if isTopTopicMatch {
                        TarotStatusPill(
                            TarotStrings.topicRecommendedSpreadBadge.resolve(locale),
                            tone: .gold,
                            showDot: true
                        )
                    }

                    Spacer()

                    SpreadMiniConstellationPreview(positions: spread.positions)
                        .frame(width: 54, height: 38)
                }

                Text(spread.name.resolve(locale))
                    .tarotFont(.cardTitle)
                    .foregroundStyle(Color(rgba: palette.textPrimary))

                Text(spread.tagline.resolve(locale))
                    .tarotFont(.body)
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
                        .tarotFont(.micro, weight: .medium, monospacedDigits: true)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                    Spacer()
                    Image(systemName: "arrow.up.right.circle.fill")
                        .tarotFont(.control)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                }
            }
            .padding(TarotSpacing.md)
            .frame(maxWidth: .infinity, minHeight: 164, alignment: .topLeading)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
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

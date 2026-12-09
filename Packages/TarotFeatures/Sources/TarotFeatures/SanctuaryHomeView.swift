import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Question-first divination home console designed for zero-experience users, with Daily Oracle and optional Classic Spreads below.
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
            VStack(alignment: .leading, spacing: TarotSpacing.lg) {
                questionDivinationHeroConsole

                dailyOracleCompactCard

                statsAndMoonBanner

                optionalClassicSpreadsSection
            }
            .padding(.horizontal, TarotSpacing.md)
            .padding(.top, TarotSpacing.xs)
            .padding(.bottom, 118)
            .frame(maxWidth: 1120)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: - 1. Primary Hero: Question-First Divination Console

    private var questionDivinationHeroConsole: some View {
        let plan = store.homeSmartPlan
        let topic = store.homeSelectedTopic

        return VStack(alignment: .leading, spacing: TarotSpacing.md) {
            // Console Header
            VStack(alignment: .leading, spacing: 6) {
                TarotStatusPill(
                    TarotStrings.appSubtitle.resolve(store.locale),
                    tone: .gold,
                    showDot: true
                )

                Text(TarotStrings.questionConsoleTitle.resolve(store.locale))
                    .tarotFont(.heroTitle)
                    .foregroundStyle(Color(rgba: palette.textPrimary))

                Text(TarotStrings.questionConsoleSubtitle.resolve(store.locale))
                    .tarotFont(.body)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Divider().overlay(Color(rgba: palette.hairlineRing))

            // Step 1: 3x2 Always-Visible Topic Grid + Live Topic Subtitle Banner
            VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                Text(TarotStrings.stepOneTopicLabel.resolve(store.locale))
                    .tarotFont(.control, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.accentGold))

                LazyVGrid(
                    columns: (fontScale == .extraLarge || store.locale == .en)
                        ? [
                            GridItem(.flexible(), spacing: 8),
                            GridItem(.flexible(), spacing: 8),
                        ]
                        : [
                            GridItem(.flexible(), spacing: 8),
                            GridItem(.flexible(), spacing: 8),
                            GridItem(.flexible(), spacing: 8),
                        ],
                    spacing: 8
                ) {
                    ForEach(ReadingTopic.allCases) { item in
                        topicTileButton(for: item)
                    }
                }

                // Live visual confirmation banner reflecting the selected topic's scope
                HStack(spacing: 8) {
                    Image(systemName: topic.systemImage)
                        .tarotFont(.support, weight: .bold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Text(topic.beginnerSubtitle.resolve(store.locale))
                        .tarotFont(.support, weight: .medium)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .fill(Color(rgba: palette.accentGold).opacity(0.11))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                .strokeBorder(Color(rgba: palette.accentGold).opacity(0.30), lineWidth: 0.9)
                        )
                )
                .accessibilityElement(children: .combine)
                .accessibilityLabel(topic.beginnerSubtitle.resolve(store.locale))
                .accessibilityIdentifier("tarot.home.topicSubtitle")
            }

            // Step 2: 4 Everyday Preset Questions + Custom Question Input
            VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                HStack {
                    Text(TarotStrings.stepTwoQuestionLabel.resolve(store.locale))
                        .tarotFont(.control, weight: .bold)
                        .foregroundStyle(Color(rgba: palette.accentGold))

                    Spacer()

                    if !store.homeQuestionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Button {
                            store.homeQuestionText = ""
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "xmark.circle.fill")
                                Text(TarotStrings.clearQuestionLabel.resolve(store.locale))
                            }
                            .tarotFont(.support, weight: .semibold)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        .accessibilityIdentifier("tarot.home.clearQuestion")
                    }
                }

                // Custom Question Input Box
                VStack(alignment: .leading, spacing: 8) {
                    TextField(
                        topic.questionInputPlaceholder.resolve(store.locale),
                        text: $store.homeQuestionText,
                        axis: .vertical
                    )
                    .lineLimit(2...4)
                    .focused($isQuestionFieldFocused)
                    .textFieldStyle(.plain)
                    .tarotFont(.leadBody, weight: .regular)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .accessibilityIdentifier("tarot.home.questionField")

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
                                .tarotFont(.support, weight: .semibold)
                                .foregroundStyle(Color(rgba: palette.accentGold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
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
                .padding(TarotSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                        .fill(Color(rgba: palette.insetFieldFill))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                                .strokeBorder(
                                    isQuestionFieldFocused
                                        ? Color(rgba: palette.accentGold).opacity(0.65)
                                        : Color(rgba: palette.hairlineRing),
                                    lineWidth: isQuestionFieldFocused ? 1.4 : 1.0
                                )
                        )
                )

                // 4 Tappable Relatable Question Templates for Selected Topic
                VStack(spacing: 8) {
                    ForEach(store.homePresetQuestions) { preset in
                        presetQuestionRow(preset)
                    }
                }
            }

            // Step 3: Zero-Jargon Reading Depth Selector + Smart Recommendation Reason
            VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                Text(TarotStrings.stepThreeDepthLabel.resolve(store.locale))
                    .tarotFont(.control, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.accentGold))

                if fontScale == .extraLarge || store.locale == .en {
                    VStack(spacing: 8) {
                        ForEach(ReadingDepthMode.allCases) { depth in
                            depthChipButton(depth: depth, plan: plan)
                        }
                    }
                } else {
                    HStack(spacing: 8) {
                        ForEach(ReadingDepthMode.allCases) { depth in
                            depthChipButton(depth: depth, plan: plan)
                        }
                    }
                }

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "wand.and.stars")
                        .tarotFont(.support, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentSecondary))
                        .padding(.top, 2)

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Text(plan.plainModeTitle.resolve(store.locale))
                                .tarotFont(.control, weight: .bold)
                                .foregroundStyle(Color(rgba: palette.textPrimary))

                            if store.homePreferredDepth == nil {
                                Text(TarotStrings.autoRecommendedBadge.resolve(store.locale))
                                    .tarotFont(.micro, weight: .bold)
                                    .foregroundStyle(Color(rgba: palette.canvasBottom))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(
                                        Capsule(style: .continuous)
                                            .fill(Color(rgba: palette.accentGold))
                                    )
                            }
                        }

                        Text(plan.matchReason.resolve(store.locale))
                            .tarotFont(.support)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .fill(Color.white.opacity(0.04))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 0.9)
                        )
                )
                .accessibilityIdentifier("tarot.home.matchReason")
            }

            // Primary Full-Width CTA: Start Guided Card Draw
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
                .padding(.vertical, 3)
            }
            .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
            .accessibilityIdentifier("tarot.home.startQuestionDraw")
        }
        .padding(TarotSpacing.lg)
        .tarotGlassSurface(.hero, cornerRadius: TarotRadius.lg)
        .animation(.spring(response: 0.28, dampingFraction: 0.84), value: store.homeSelectedTopic)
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
                Text(topic.localizedName.resolve(store.locale))
                    .tarotFont(.control, weight: .semibold)
                    .lineLimit(1)
                    .allowsTightening(true)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(
                isSelected
                    ? Color(rgba: palette.canvasBottom)
                    : Color(rgba: palette.textPrimary)
            )
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 6)
            .padding(.vertical, 11)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(rgba: palette.accentGold),
                                    Color(rgba: palette.accentGold).opacity(0.86),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.45), lineWidth: 1)
                        )
                        .shadow(color: Color(rgba: palette.accentGold).opacity(0.28), radius: 8, x: 0, y: 3)
                } else {
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                        )
                }
            }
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
            HStack(spacing: 10) {
                Text(preset.tag.resolve(store.locale))
                    .tarotFont(.micro, weight: .bold)
                    .foregroundStyle(
                        isChosen
                            ? Color(rgba: palette.canvasBottom)
                            : Color(rgba: palette.accentGold)
                    )
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule(style: .continuous)
                            .fill(
                                isChosen
                                    ? Color(rgba: palette.accentGold)
                                    : Color(rgba: palette.accentGold).opacity(0.14)
                            )
                    )

                Text(resolvedText)
                    .tarotFont(.body, weight: isChosen ? .semibold : .regular)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 4)

                Image(systemName: isChosen ? "checkmark.circle.fill" : "plus.circle")
                    .tarotFont(.control)
                    .foregroundStyle(
                        isChosen
                            ? Color(rgba: palette.accentGold)
                            : Color(rgba: palette.textMuted)
                    )
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                    .fill(isChosen ? Color(rgba: palette.accentGold).opacity(0.14) : Color.white.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                            .strokeBorder(
                                isChosen
                                    ? Color(rgba: palette.accentGold).opacity(0.65)
                                    : Color(rgba: palette.hairlineRing),
                                lineWidth: isChosen ? 1.3 : 0.9
                            )
                    )
            )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .accessibilityIdentifier("tarot.home.preset.\(preset.id)")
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
            VStack(spacing: 3) {
                HStack(spacing: 3) {
                    if isAutoRecommended {
                        Image(systemName: "sparkle")
                            .tarotFont(.micro, weight: .bold)
                    }
                    Text(depth.cardCountLabel.resolve(store.locale))
                        .tarotFont(.support, weight: .semibold)
                        .lineLimit(1)
                        .allowsTightening(true)
                        .minimumScaleFactor(0.72)
                }
            }
            .foregroundStyle(
                isActive
                    ? Color(rgba: palette.canvasBottom)
                    : Color(rgba: palette.textPrimary)
            )
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 5)
            .padding(.vertical, 10)
            .background {
                if isActive {
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .fill(Color(rgba: palette.accentGold))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.40), lineWidth: 1)
                        )
                } else {
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .fill(Color.white.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                        )
                }
            }
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityAddTraits(isActive ? .isSelected : [])
        .accessibilityIdentifier("tarot.home.depth.\(depth.rawValue)")
    }

    // MARK: - 2. Compact Daily Oracle Card

    private var dailyOracleCompactCard: some View {
        let todayRecord = store.todayDailyReading
        let todayCard: TarotCard? = todayRecord?.drawnCards.first.flatMap { TarotDeckCatalog.card(id: $0.cardId) }
        let todayOrientation = todayRecord?.drawnCards.first?.orientation ?? .upright
        let resolvedAnswer = todayRecord.map { SpreadSynthesisEngine.resolveQuestionAnswer(for: $0) }

        return HStack(spacing: TarotSpacing.md) {
            VStack(alignment: .leading, spacing: TarotSpacing.xs) {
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
                        .tarotFont(.body)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .lineLimit(3)

                    Button {
                        store.inspectedCard = todayCard
                    } label: {
                        Label(
                            todayCard.affirmation.resolve(store.locale),
                            systemImage: "sparkle.magnifyingglass"
                        )
                        .lineLimit(1)
                    }
                    .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: false))
                } else {
                    Text(TarotSpreadsRegistry.dailySpread.tagline.resolve(store.locale))
                        .tarotFont(.cardTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))

                    Text(TarotSpreadsRegistry.dailySpread.description.resolve(store.locale))
                        .tarotFont(.body)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .lineLimit(2)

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
                        TarotCardBackView(compact: true, isHighlighted: true)
                    }
                }
                .frame(width: 78, height: 128)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.lg)
    }

    // MARK: - 3. Mindful Streak & Lunar Banner

    private var statsAndMoonBanner: some View {
        let moon = store.currentMoonPhase
        let unlockedCount = store.collection.unlockedByCardId.count
        let progressFraction = Double(unlockedCount) / 78.0

        return VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            HStack(spacing: TarotSpacing.sm) {
                HStack(spacing: 10) {
                    Image(systemName: "flame.fill")
                        .tarotFont(.control, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(TarotStrings.streakLabel.resolve(store.locale))
                            .tarotFont(.micro, weight: .medium)
                            .foregroundStyle(Color(rgba: palette.textMuted))
                        Text("\(store.collection.dailyStreak)")
                            .tarotFont(.cardTitle, design: .rounded, monospacedDigits: true)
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
                    VStack(alignment: .leading, spacing: 2) {
                        Text(TarotStrings.collectionProgressLabel.resolve(store.locale))
                            .tarotFont(.micro, weight: .medium)
                            .foregroundStyle(Color(rgba: palette.textMuted))
                        Text("\(unlockedCount) / 78")
                            .tarotFont(.cardTitle, design: .rounded, monospacedDigits: true)
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(TarotSpacing.sm)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.sm)
            }

            HStack(spacing: 10) {
                Image(systemName: "moon.stars.fill")
                    .tarotFont(.sectionTitle)
                    .foregroundStyle(Color(rgba: palette.accentGold))
                Text(moon.ritualGuidance.resolve(store.locale))
                    .tarotFont(.body)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(TarotSpacing.sm)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.sm)
        }
    }

    // MARK: - 4. Optional Classic Tarot Spreads (Ordered by Selected Topic)

    private var optionalClassicSpreadsSection: some View {
        let ordered = store.homeOrderedSpreads
        let topRecommendedId = ordered.first?.id

        return VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            HStack {
                Text(TarotStrings.classicSpreadsDisclosureTitle.resolve(store.locale))
                    .tarotFont(.cardTitle)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                Spacer()
                TarotGlassBadge(
                    text: store.homeSelectedTopic.localizedName.resolve(store.locale),
                    systemImage: store.homeSelectedTopic.systemImage
                )
            }

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 270), spacing: TarotSpacing.md)],
                spacing: TarotSpacing.md
            ) {
                ForEach(ordered) { spread in
                    SpreadGlassCard(
                        spread: spread,
                        isTopTopicMatch: spread.id == topRecommendedId,
                        locale: store.locale
                    ) {
                        isQuestionFieldFocused = false
                        store.startRitual(
                            spread: spread,
                            topic: store.homeSelectedTopic,
                            prefilledQuestion: store.homeQuestionText.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                    }
                }
            }
        }
    }
}

private struct SpreadGlassCard: View {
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
            .frame(maxWidth: .infinity, minHeight: 168, alignment: .topLeading)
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

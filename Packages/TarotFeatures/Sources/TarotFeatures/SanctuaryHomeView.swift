import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Atmospheric, low-text, large-typography Tarot Sanctuary Home screen (`问卜解惑`):
/// 1. Sacred Astrolabe Halo + Fanned 4-Deck Tarot Card Showcase floating in the starlit sky
/// 2. Poetic Serif Hero Prompt + 1-line Topic Whisper + Spacious Floating Topic Pills
/// 3. Question Glass Vessel (Large 16.5pt Input + 4 Concise Spoken Inspiration Pills — purely for question selection)
/// 4. Standalone Card-Count Glass Selector (`1张 · 速答` / `3张 · 脉络` / `5张 · 深剖` — completely independent from question presets) + Gold CTA
/// Daily One-Card Oracle (`今日星谕`) lives in `塔罗探索` (`AcademyPlaygroundView`) so the Sanctuary stays pure and uncrowded.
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
            VStack(spacing: 13) {
                sanctuaryAstrolabeDeckAltar

                sanctuaryHeroHeading

                sanctuaryTopicPillGrid

                sanctuaryQuestionAltarVessel

                sanctuaryDrawCountSelectorBar

                sanctuaryStartDrawButton

                exploreClassicSpreadsWhisperLink
            }
            .padding(.horizontal, TarotSpacing.md)
            .padding(.top, 4)
            .padding(.bottom, 102)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .tarotTabBarScrollTracking(store)
    }

    // MARK: - 1. Sacred Astrolabe Halo & Fanned 4-Deck Tarot Card Showcase

    private var sanctuaryAstrolabeDeckAltar: some View {
        let activeEdition = store.preferences.deckEdition
        let editions = TarotDeckEdition.allCases
        let fanAngles: [Double] = [-10.0, -3.4, 3.4, 10.0]
        let fanArchOffsets: [CGFloat] = [8, 1, 1, 8]

        return ZStack {
            SanctuaryAstrolabeHaloView()
                .frame(height: 164)
                .allowsHitTesting(false)

            HStack(alignment: .bottom, spacing: fontScale == .extraLarge ? 8 : 12) {
                ForEach(Array(editions.enumerated()), id: \.element.id) { index, edition in
                    let isSelected = (activeEdition == edition)
                    let angle = index < fanAngles.count ? fanAngles[index] : 0
                    let archY = index < fanArchOffsets.count ? fanArchOffsets[index] : 0

                    Button {
                        isQuestionFieldFocused = false
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
                            store.setDeckEdition(edition)
                        }
                    } label: {
                        VStack(spacing: 8) {
                            TarotCardBackView(
                                compact: true,
                                isHighlighted: isSelected,
                                edition: edition
                            )
                            .frame(width: 56, height: 93)
                            .scaleEffect(isSelected ? 1.10 : 0.96)
                            .rotationEffect(.degrees(isSelected ? angle * 0.40 : angle))
                            .offset(y: isSelected ? -7 : archY)
                            .shadow(
                                color: isSelected
                                    ? Color(rgba: palette.accentGold).opacity(0.50)
                                    : Color.black.opacity(0.38),
                                radius: isSelected ? 14 : 6,
                                y: isSelected ? 5 : 3
                            )

                            VStack(spacing: 3) {
                                Text(edition.shortName.resolve(store.locale))
                                    .font(
                                        .system(
                                            size: 14.0 * fontScale.chromeScaleFactor,
                                            weight: isSelected ? .bold : .medium,
                                            design: .rounded
                                        )
                                    )
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.82)
                                    .foregroundStyle(
                                        isSelected
                                            ? Color(rgba: palette.accentGold)
                                            : Color(rgba: palette.textSecondary).opacity(0.88)
                                    )

                                Circle()
                                    .fill(
                                        isSelected
                                            ? Color(rgba: palette.accentGold)
                                            : Color.clear
                                    )
                                    .frame(width: 5, height: 5)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 10)
                        .padding(.bottom, 2)
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .accessibilityIdentifier("tarot.home.deck.\(edition.rawValue)")
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.home.deckSwitcher")
    }

    // MARK: - 2. Poetic Serif Hero Heading & Concise Topic Whisper

    private var sanctuaryHeroHeading: some View {
        let topic = store.homeSelectedTopic
        let whisperText = topic.sanctuaryWhisper.resolve(store.locale)

        return VStack(spacing: 6) {
            Text(TarotStrings.questionConsoleTitle.resolve(store.locale))
                .font(
                    .system(
                        size: 24.0 * fontScale.scaleFactor,
                        weight: .bold,
                        design: .serif
                    )
                )
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .multilineTextAlignment(.center)

            HStack(spacing: 6) {
                Image(systemName: topic.systemImage)
                    .font(.system(size: 13.5 * fontScale.scaleFactor, weight: .semibold))
                    .foregroundStyle(Color(rgba: palette.accentGold))
                Text(whisperText)
                    .font(
                        .system(
                            size: 15.0 * fontScale.scaleFactor,
                            weight: .medium,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(whisperText)
            .accessibilityIdentifier("tarot.home.topicSubtitle")
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - 3. Spacious Floating Topic Pills

    private var sanctuaryTopicPillGrid: some View {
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
                topicPillButton(for: item)
            }
        }
    }

    private func topicPillButton(for topic: ReadingTopic) -> some View {
        let isSelected = (store.homeSelectedTopic == topic)

        return Button {
            isQuestionFieldFocused = false
            store.selectHomeTopic(topic)
        } label: {
            HStack(spacing: 5) {
                Image(systemName: topic.systemImage)
                    .font(.system(size: 13.5 * fontScale.chromeScaleFactor, weight: .semibold))
                    .foregroundStyle(
                        isSelected
                            ? Color(rgba: palette.accentGold)
                            : Color(rgba: palette.textSecondary)
                    )

                Text(topic.sanctuaryPillName.resolve(store.locale))
                    .font(
                        .system(
                            size: 15.0 * fontScale.chromeScaleFactor,
                            weight: isSelected ? .bold : .medium,
                            design: .rounded
                        )
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.84)
                    .foregroundStyle(
                        isSelected
                            ? Color(rgba: palette.textPrimary)
                            : Color(rgba: palette.textSecondary)
                    )
            }
            .frame(maxWidth: .infinity, minHeight: 38)
            .padding(.horizontal, 8)
            .background(
                Capsule(style: .continuous)
                    .fill(
                        isSelected
                            ? Color(rgba: palette.accentGold).opacity(0.20)
                            : Color(rgba: palette.glassFill).opacity(0.55)
                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .strokeBorder(
                                isSelected
                                    ? Color(rgba: palette.accentGold).opacity(0.86)
                                    : Color(rgba: palette.hairlineRing),
                                lineWidth: isSelected ? 1.35 : 0.9
                            )
                    )
                    .shadow(
                        color: isSelected
                            ? Color(rgba: palette.accentGold).opacity(0.20)
                            : Color.clear,
                        radius: 8,
                        y: 2
                    )
            )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("tarot.home.topic.\(topic.rawValue)")
    }

    // MARK: - 4. Question & Inspiration Glass Vessel (Option 1 — Strictly Decoupled from Card Count)

    private var sanctuaryQuestionAltarVessel: some View {
        let topic = store.homeSelectedTopic
        let allPresets = store.homePresetQuestions
        let hasQuestionText = !store.homeQuestionText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty

        return VStack(alignment: .leading, spacing: 11) {
            // A. Large, Clear Altar Question Input Well
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top, spacing: 8) {
                    TextField(
                        topic.sanctuaryPlaceholder.resolve(store.locale),
                        text: $store.homeQuestionText,
                        axis: .vertical
                    )
                    .lineLimit(2...4)
                    .focused($isQuestionFieldFocused)
                    .textFieldStyle(.plain)
                    .font(
                        .system(
                            size: 16.5 * fontScale.scaleFactor,
                            weight: .medium,
                            design: .rounded
                        )
                    )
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
                            .font(.system(size: 13.0 * fontScale.chromeScaleFactor, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(Color.white.opacity(0.09))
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
                            .font(.system(size: 13.0 * fontScale.chromeScaleFactor, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color(rgba: palette.accentGold))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 5)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(Color(rgba: palette.accentGold).opacity(0.15))
                            )
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        .accessibilityIdentifier("tarot.home.dismissKeyboard")
                    }
                }
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 11)
            .frame(minHeight: 54, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                    .fill(Color(rgba: palette.insetFieldFill))
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                            .strokeBorder(
                                isQuestionFieldFocused
                                    ? Color(rgba: palette.accentGold).opacity(0.75)
                                    : Color(rgba: palette.hairlineRing),
                                lineWidth: isQuestionFieldFocused ? 1.35 : 1.0
                            )
                    )
            )

            // B. 4 Concise, Large-Font Spoken Inspiration Pills (Only fills question text; never alters 1 / 3 / 5 card count)
            LazyVGrid(
                columns: fontScale == .extraLarge
                    ? [GridItem(.flexible(), spacing: 8)]
                    : [
                        GridItem(.flexible(), spacing: 8),
                        GridItem(.flexible(), spacing: 8),
                    ],
                spacing: 8
            ) {
                ForEach(allPresets) { preset in
                    presetInspirationButton(preset)
                }
            }
        }
        .padding(14)
        .tarotGlassSurface(.hero, cornerRadius: TarotRadius.lg)
        .animation(.spring(response: 0.26, dampingFraction: 0.86), value: store.homeSelectedTopic)
    }

    // MARK: - 5. Standalone Card-Count Selector (Option 2 — Independent 1 / 3 / 5 Card Choice)

    private var sanctuaryDrawCountSelectorBar: some View {
        HStack(spacing: 6) {
            ForEach(ReadingDepthMode.allCases) { depth in
                depthChipButton(depth: depth)
            }
        }
        .padding(5)
        .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.home.depthSelector")
    }

    // MARK: - 6. Prominent Luminous Gold Ritual CTA

    private var sanctuaryStartDrawButton: some View {
        Button {
            isQuestionFieldFocused = false
            store.startQuestionReading()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.system(size: 16.0 * fontScale.chromeScaleFactor, weight: .bold))
                Text(TarotStrings.sanctuaryStartDrawCTA.resolve(store.locale))
                    .font(.system(size: 17.0 * fontScale.chromeScaleFactor, weight: .bold, design: .rounded))
                Image(systemName: "arrow.right")
                    .font(.system(size: 15.0 * fontScale.chromeScaleFactor, weight: .bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 5)
        }
        .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
        .accessibilityIdentifier("tarot.home.startQuestionDraw")
    }

    private func presetInspirationButton(_ preset: PresetQuestionTemplate) -> some View {
        let resolvedFullQuestion = preset.question.resolve(store.locale)
        let chipText = preset.sanctuaryChipLabel.resolve(store.locale)
        let isChosen = store.homeQuestionText.trimmingCharacters(in: .whitespacesAndNewlines) == resolvedFullQuestion

        return Button {
            isQuestionFieldFocused = false
            store.selectHomePresetQuestion(preset)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: isChosen ? "checkmark.circle.fill" : "sparkle")
                    .font(.system(size: 13.0 * fontScale.scaleFactor, weight: .semibold))
                    .foregroundStyle(
                        isChosen
                            ? Color(rgba: palette.accentGold)
                            : Color(rgba: palette.accentGold).opacity(0.75)
                    )

                Text(chipText)
                    .font(
                        .system(
                            size: 14.5 * fontScale.scaleFactor,
                            weight: isChosen ? .bold : .medium,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(
                        isChosen
                            ? Color(rgba: palette.textPrimary)
                            : Color(rgba: palette.textSecondary)
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 11)
            .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                    .fill(isChosen ? Color(rgba: palette.accentGold).opacity(0.17) : Color.white.opacity(0.045))
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                            .strokeBorder(
                                isChosen
                                    ? Color(rgba: palette.accentGold).opacity(0.76)
                                    : Color(rgba: palette.hairlineRing).opacity(0.78),
                                lineWidth: isChosen ? 1.25 : 0.85
                            )
                    )
            )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .accessibilityIdentifier("tarot.home.preset.\(preset.id)")
    }

    private func depthChipButton(depth: ReadingDepthMode) -> some View {
        let isActive = (store.homeSelectedDepth == depth)

        return Button {
            isQuestionFieldFocused = false
            withAnimation(.spring(response: 0.25, dampingFraction: 0.84)) {
                store.selectHomeDepth(depth)
            }
        } label: {
            Text(depth.compactSanctuaryLabel.resolve(store.locale))
                .font(
                    .system(
                        size: 15.0 * fontScale.chromeScaleFactor,
                        weight: isActive ? .bold : .medium,
                        design: .rounded
                    )
                )
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .foregroundStyle(
                    isActive
                        ? Color(rgba: palette.textPrimary)
                        : Color(rgba: palette.textSecondary)
                )
                .frame(maxWidth: .infinity, minHeight: 38)
                .padding(.horizontal, 8)
                .background(
                    Capsule(style: .continuous)
                        .fill(
                            isActive
                                ? Color(rgba: palette.accentGold).opacity(0.22)
                                : Color.clear
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(
                                    isActive
                                        ? Color(rgba: palette.accentGold).opacity(0.86)
                                        : Color.clear,
                                    lineWidth: isActive ? 1.3 : 0
                                )
                        )
                        .shadow(
                            color: isActive
                                ? Color(rgba: palette.accentGold).opacity(0.18)
                                : Color.clear,
                            radius: 6,
                            y: 2
                        )
                )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityAddTraits(isActive ? .isSelected : [])
        .accessibilityIdentifier("tarot.home.depth.\(depth.rawValue)")
    }

    // MARK: - 5. Whisper-Quiet Classic Spreads Link (No Bulky Card Box)

    private var exploreClassicSpreadsWhisperLink: some View {
        Button {
            isQuestionFieldFocused = false
            store.openClassicSpreadsInPlayground()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 13.0 * fontScale.scaleFactor, weight: .semibold))
                    .foregroundStyle(Color(rgba: palette.accentGold).opacity(0.85))
                Text(TarotStrings.sanctuaryExploreSpreadsWhisper.resolve(store.locale))
                    .font(.system(size: 13.5 * fontScale.scaleFactor, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.textSecondary).opacity(0.88))
                Image(systemName: "chevron.right")
                    .font(.system(size: 11.5 * fontScale.scaleFactor, weight: .bold))
                    .foregroundStyle(Color(rgba: palette.textMuted))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .accessibilityIdentifier("tarot.home.exploreSpreadsLink")
    }
}

/// Celestial sacred-geometry astrolabe halo floating behind the fanned 4-deck Tarot altar showcase.
private struct SanctuaryAstrolabeHaloView: View {
    @Environment(\.tarotPalette) private var palette

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [
                    Color(rgba: palette.accentGold).opacity(0.22),
                    Color(rgba: palette.nebulaGlowPrimary).opacity(0.24),
                    Color.clear,
                ],
                center: .center,
                startRadius: 8,
                endRadius: 175
            )

            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.50)
                let gold = Color(rgba: palette.accentGold)
                let secondary = Color(rgba: palette.accentSecondary)

                // Outer & inner sacred astrolabe ellipses
                let outerRx = min(size.width * 0.46, 170)
                let outerRy: CGFloat = 62
                let outerRect = CGRect(
                    x: center.x - outerRx,
                    y: center.y - outerRy,
                    width: outerRx * 2,
                    height: outerRy * 2
                )
                context.stroke(
                    Path(ellipseIn: outerRect),
                    with: .color(gold.opacity(0.24)),
                    lineWidth: 0.9
                )

                let innerRx = outerRx * 0.78
                let innerRy = outerRy * 0.76
                let innerRect = CGRect(
                    x: center.x - innerRx,
                    y: center.y - innerRy,
                    width: innerRx * 2,
                    height: innerRy * 2
                )
                context.stroke(
                    Path(ellipseIn: innerRect),
                    with: .color(secondary.opacity(0.20)),
                    style: StrokeStyle(lineWidth: 0.75, dash: [3, 4])
                )

                // 12 degree ticks & 4 cardinal star diamonds around the astrolabe ring
                for step in 0..<12 {
                    let angle = (Double(step) / 12.0) * (.pi * 2.0)
                    let cosA = CGFloat(cos(angle))
                    let sinA = CGFloat(sin(angle))
                    let p1 = CGPoint(
                        x: center.x + cosA * (outerRx - 4),
                        y: center.y + sinA * (outerRy - 3)
                    )
                    let p2 = CGPoint(
                        x: center.x + cosA * (outerRx + 4),
                        y: center.y + sinA * (outerRy + 3)
                    )
                    var tick = Path()
                    tick.move(to: p1)
                    tick.addLine(to: p2)
                    context.stroke(
                        tick,
                        with: .color(gold.opacity(step % 3 == 0 ? 0.52 : 0.22)),
                        lineWidth: step % 3 == 0 ? 1.2 : 0.7
                    )

                    if step % 3 == 0 {
                        let starCenter = CGPoint(
                            x: center.x + cosA * (outerRx + 10),
                            y: center.y + sinA * (outerRy + 7)
                        )
                        var diamond = Path()
                        let r: CGFloat = 2.6
                        diamond.move(to: CGPoint(x: starCenter.x, y: starCenter.y - r))
                        diamond.addLine(to: CGPoint(x: starCenter.x + r, y: starCenter.y))
                        diamond.addLine(to: CGPoint(x: starCenter.x, y: starCenter.y + r))
                        diamond.addLine(to: CGPoint(x: starCenter.x - r, y: starCenter.y))
                        diamond.closeSubpath()
                        context.fill(diamond, with: .color(gold.opacity(0.68)))
                    }
                }
            }
        }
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

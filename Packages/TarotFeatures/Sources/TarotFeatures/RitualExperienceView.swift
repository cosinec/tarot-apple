import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Full-screen interactive Tarot reading experience supporting both the 2-step Guided Question Flow and the 4-stage Classic Ritual.
public struct RitualExperienceView: View {
    @Bindable var store: TarotAppStore
    @State private var journalDraftNote: String = ""
    @State private var selectedMood: MoodTag?
    @State private var showAdvancedMechanics: Bool = false
    @State private var isDeckUnfurled: Bool = false
    @FocusState private var isTextFieldFocused: Bool
    @Environment(\.tarotPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some View {
        ZStack {
            TarotModalSheetBackground(palette: palette)
                .ignoresSafeArea()

            if let session = store.activeRitual {
                VStack(spacing: 0) {
                    ritualHeader(session: session)
                        .padding(.horizontal, TarotSpacing.md)
                        .padding(.vertical, TarotSpacing.sm)

                    ScrollView {
                        VStack(spacing: TarotSpacing.lg) {
                            switch session.stage {
                            case .intention:
                                intentionStageView(session: session)
                            case .shuffleCut:
                                shuffleAndCutStageView(session: session)
                            case .fanDraw:
                                fanDrawStageView(session: session)
                            case .revelation:
                                revelationStageView(session: session)
                            }
                        }
                        .padding(.horizontal, TarotSpacing.md)
                        .padding(.top, TarotSpacing.xs)
                        .padding(.bottom, TarotSpacing.xxl)
                        .frame(maxWidth: 1020)
                        .frame(maxWidth: .infinity)
                    }
                    .id(session.stage)
                    .scrollDismissesKeyboard(.interactively)
                }
            }
        }
    }

    // MARK: - Header

    private func ritualHeader(session: ActiveRitualSession) -> some View {
        HStack(spacing: TarotSpacing.sm) {
            Button {
                isTextFieldFocused = false
                store.dismissRitual()
            } label: {
                Image(systemName: "xmark")
                    .tarotFont(.control, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .frame(width: 38, height: 38)
                    .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityIdentifier("tarot.ritual.close")

            Spacer()

            if session.isGuidedQuestionFlow {
                guidedStepHeaderPill(session: session)
            } else {
                classicStepHeaderPill(session: session)
            }

            Spacer()

            // Symmetric layout balance spacer (avoids duplicating step numbers in header)
            Color.clear
                .frame(width: 38, height: 38)
                .accessibilityHidden(true)
        }
        .animation(.spring(response: 0.26, dampingFraction: 0.86), value: session.stage)
    }

    private func guidedStepHeaderPill(session: ActiveRitualSession) -> some View {
        let isReveal = (session.stage == .revelation)
        let steps: [(id: Int, label: String, active: Bool, done: Bool)] = [
            (
                0,
                "1 · \(TarotStrings.guidedDrawStepBadge.resolve(store.locale))",
                !isReveal,
                isReveal
            ),
            (
                1,
                "2 · \(TarotStrings.answerRevealStepBadge.resolve(store.locale))",
                isReveal,
                false
            ),
        ]

        return HStack(spacing: 4) {
            ForEach(steps, id: \.id) { step in
                Text(step.label)
                    .tarotFont(.support, weight: .semibold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                    .foregroundStyle(
                        step.active
                            ? Color(rgba: palette.textPrimary)
                            : (step.done ? Color(rgba: palette.accentGold) : Color(rgba: palette.textMuted))
                    )
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background {
                        if step.active {
                            Capsule(style: .continuous)
                                .fill(Color(rgba: palette.glassElevatedFill))
                                .overlay(
                                    Capsule(style: .continuous)
                                        .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                                )
                        }
                    }
            }
        }
        .padding(3)
        .background(
            Capsule(style: .continuous)
                .fill(Color(rgba: palette.insetFieldFill))
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                )
        )
    }

    private func classicStepHeaderPill(session: ActiveRitualSession) -> some View {
        HStack(spacing: 4) {
            ForEach(RitualStage.allCases, id: \.rawValue) { step in
                let active = step == session.stage
                let completed = step < session.stage
                Text(step.title.resolve(store.locale))
                    .tarotFont(.micro, weight: .medium)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                    .foregroundStyle(
                        active
                            ? Color(rgba: palette.textPrimary)
                            : (completed ? Color(rgba: palette.accentGold) : Color(rgba: palette.textMuted))
                    )
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background {
                        if active {
                            Capsule(style: .continuous)
                                .fill(Color(rgba: palette.glassElevatedFill))
                                .overlay(
                                    Capsule(style: .continuous)
                                        .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                                )
                        }
                    }
            }
        }
        .padding(3)
        .background(
            Capsule(style: .continuous)
                .fill(Color(rgba: palette.insetFieldFill))
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                )
        )
    }

    private func resolvedDisplayQuestion(for session: ActiveRitualSession) -> String {
        let trimmed = session.question.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            return trimmed
        }
        return QuestionDivinationAdvisor.presetQuestions(for: session.topic).first?.question.resolve(store.locale)
            ?? session.topic.beginnerSubtitle.resolve(store.locale)
    }

    private func questionContextBanner(session: ActiveRitualSession) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                TarotGlassBadge(
                    text: session.topic.localizedName.resolve(store.locale),
                    systemImage: session.topic.systemImage
                )
                Spacer()
                Text(session.spread.name.resolve(store.locale))
                    .tarotFont(.micro, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.accentGold))
            }

            Text("“\(resolvedDisplayQuestion(for: session))”")
                .tarotFont(.cardTitle)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(TarotSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("tarot.ritual.questionBanner")
    }

    // MARK: - Stage 1 (Classic Flow Only): Intention

    private func intentionStageView(session: ActiveRitualSession) -> some View {
        VStack(alignment: .leading, spacing: TarotSpacing.lg) {
            VStack(alignment: .leading, spacing: TarotSpacing.xs) {
                TarotGlassBadge(
                    text: "\(session.spread.cardCount) Cards · \(session.spread.difficulty.localizedName.resolve(store.locale))",
                    systemImage: session.spread.systemImage
                )
                Text(session.spread.name.resolve(store.locale))
                    .tarotFont(.heroTitle)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                Text(session.spread.description.resolve(store.locale))
                    .tarotFont(.body)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(TarotSpacing.lg)
            .tarotGlassSurface(.hero, cornerRadius: TarotRadius.lg)

            // Topic selection grid
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8),
                ],
                spacing: 8
            ) {
                ForEach(ReadingTopic.allCases) { topic in
                    let selected = session.topic == topic
                    Button {
                        isTextFieldFocused = false
                        store.updateRitualTopic(topic)
                    } label: {
                        Label(topic.localizedName.resolve(store.locale), systemImage: topic.systemImage)
                            .tarotFont(.control, weight: .semibold)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .foregroundStyle(selected ? Color(rgba: palette.canvasBottom) : Color(rgba: palette.textPrimary))
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                    .fill(selected ? Color(rgba: palette.accentGold) : Color.white.opacity(0.08))
                            )
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                }
            }

            // Question input + inspiration prompts
            VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                TextField(
                    session.topic.questionInputPlaceholder.resolve(store.locale),
                    text: Binding(
                        get: { session.question },
                        set: { store.updateRitualQuestion($0) }
                    ),
                    axis: .vertical
                )
                .lineLimit(2...4)
                .focused($isTextFieldFocused)
                .textFieldStyle(.plain)
                .tarotFont(.leadBody, weight: .regular)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .padding(TarotSpacing.md)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

                Text(TarotStrings.inspirationPromptsLabel.resolve(store.locale))
                    .tarotFont(.control, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.accentGold))

                ForEach(TarotSpreadsRegistry.suggestedPrompts(for: session.topic, locale: store.locale), id: \.self) { suggestion in
                    Button {
                        isTextFieldFocused = false
                        store.updateRitualQuestion(suggestion)
                    } label: {
                        HStack {
                            Image(systemName: "sparkle")
                                .tarotFont(.micro, weight: .semibold)
                                .foregroundStyle(Color(rgba: palette.accentGold))
                            Text(suggestion)
                                .tarotFont(.body)
                                .foregroundStyle(Color(rgba: palette.textPrimary))
                                .multilineTextAlignment(.leading)
                            Spacer()
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .tarotGlassSurface(.card, cornerRadius: TarotRadius.sm)
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                }
            }

            HStack {
                Spacer()
                Button {
                    isTextFieldFocused = false
                    store.advanceToShuffleStage()
                } label: {
                    Label(TarotStrings.beginShuffleButton.resolve(store.locale), systemImage: "arrow.triangle.2.circlepath")
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
                .accessibilityIdentifier("tarot.ritual.beginShuffle")
                Spacer()
            }
        }
    }

    // MARK: - Stage 2 (Classic Flow Only): Shuffle & Cut

    private func shuffleAndCutStageView(session: ActiveRitualSession) -> some View {
        VStack(spacing: TarotSpacing.lg) {
            questionContextBanner(session: session)

            Button {
                store.performRitualShuffle()
            } label: {
                ZStack {
                    ForEach(0..<7, id: \.self) { layer in
                        let angleOffset = Double(layer - 3) * (session.shuffleCount.isMultiple(of: 2) ? 4.5 : -5.2)
                        let xShift = CGFloat(layer - 3) * (session.cutRatio - 0.5) * 34
                        TarotCardBackView(compact: false, isHighlighted: layer == 6)
                            .frame(width: 138, height: 228)
                            .rotationEffect(.degrees(angleOffset))
                            .offset(x: xShift, y: CGFloat(6 - layer) * -2.0)
                            .animation(.spring(response: 0.42, dampingFraction: 0.72), value: session.shuffleCount)
                            .animation(.easeOut(duration: 0.2), value: session.cutRatio)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 260)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle(pressedScale: 0.985))

            Button {
                store.performRitualShuffle()
            } label: {
                Label(
                    "\(TarotStrings.shuffleTapButton.resolve(store.locale)) (×\(session.shuffleCount))",
                    systemImage: "sparkles"
                )
            }
            .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: false))

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(TarotStrings.cutRatioLabel.resolve(store.locale))
                        .tarotFont(.body, weight: .medium)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                    Spacer()
                    Text("\(Int((session.cutRatio * 78).rounded())) / 78")
                        .tarotFont(.support, weight: .semibold, monospacedDigits: true)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                }
                Slider(
                    value: Binding(
                        get: { session.cutRatio },
                        set: { store.updateCutRatio($0) }
                    ),
                    in: 0.12...0.88
                )
                .tint(Color(rgba: palette.accentGold))
            }
            .padding(TarotSpacing.md)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

            Button {
                store.advanceToFanDraw()
            } label: {
                Label(TarotStrings.proceedToDrawButton.resolve(store.locale), systemImage: "hand.tap.fill")
            }
            .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
            .accessibilityIdentifier("tarot.ritual.proceedToDraw")
        }
    }

    // MARK: - Guided Step 1 / Classic Stage 3: Gacha-Style 1-Prompt-1-Tap Flip & Deposit Table

    private func triggerDeckUnfurlAnimation() {
        if reduceMotion {
            isDeckUnfurled = true
            return
        }
        isDeckUnfurled = false
        Task { @MainActor in
            await Task.yield()
            withAnimation(.spring(response: 0.56, dampingFraction: 0.78)) {
                isDeckUnfurled = true
            }
        }
    }

    private func fanDrawStageView(session: ActiveRitualSession) -> some View {
        let currentSlotIndex = session.drawnCards.count
        let activePos = session.spread.positions.indices.contains(currentSlotIndex)
            ? session.spread.positions[currentSlotIndex]
            : nil
        let totalDeckCount = session.shuffledDeck.count
        let rowRanges: [Range<Int>] = [
            0..<min(26, totalDeckCount),
            min(26, totalDeckCount)..<min(52, totalDeckCount),
            min(52, totalDeckCount)..<totalDeckCount,
        ]

        return VStack(spacing: TarotSpacing.md) {
            // 1. Live 4-Deck Edition Switcher Bar
            inlineDeckEditionSwitcherBar

            // 2. Single-Question Focal Prompt Card (One Prompt at a Time, Zero Meta-Boilerplate)
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    TarotGlassBadge(
                        text: session.topic.localizedName.resolve(store.locale),
                        systemImage: session.topic.systemImage
                    )

                    Spacer()

                    TarotStatusPill(
                        TarotStrings.gachaPromptStepBadge(
                            current: min(currentSlotIndex + 1, session.spread.cardCount),
                            total: session.spread.cardCount
                        ).resolve(store.locale),
                        tone: .gold,
                        showDot: true
                    )
                }

                Text("“\(resolvedDisplayQuestion(for: session))”")
                    .tarotFont(.cardTitle)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .fixedSize(horizontal: false, vertical: true)

                if let activePos {
                    let plainRole = QuestionDivinationAdvisor.plainSlotRoleTitle(
                        positionKey: activePos.key,
                        fallback: activePos.title
                    ).resolve(store.locale)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Image(systemName: "sparkle")
                                .tarotFont(.micro, weight: .bold)
                                .foregroundStyle(Color(rgba: palette.accentGold))
                            Text(
                                activeSlotAttributedPrompt(
                                    prefix: TarotStrings.currentSlotPromptPrefix.resolve(store.locale),
                                    role: plainRole
                                )
                            )
                            .tarotFont(.support)
                            .fixedSize(horizontal: false, vertical: true)
                        }

                        Text(activePos.description.resolve(store.locale))
                            .tarotFont(.micro)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .id("active-prompt-\(currentSlotIndex)")
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    .padding(.horizontal, 11)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                            .fill(Color(rgba: palette.accentGold).opacity(0.12))
                            .overlay(
                                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                    .strokeBorder(Color(rgba: palette.accentGold).opacity(0.32), lineWidth: 0.9)
                            )
                    )
                }
            }
            .padding(TarotSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
            .animation(.spring(response: 0.34, dampingFraction: 0.82), value: currentSlotIndex)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("tarot.ritual.questionBanner")

            // 3. Live Gacha Collected Card Slot Tray (Immediate 3D Face-Up Flip & Deposit + 1-Line Plain Takeaway)
            gachaCollectedSlotTray(session: session, currentSlotIndex: currentSlotIndex)

            // 4. Staggered-Unfurl 78-Card Celestial Spread Table
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "hand.tap.fill")
                        .tarotFont(.micro, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Text(TarotStrings.cardTableSwipeHint.resolve(store.locale))
                        .tarotFont(.micro, weight: .medium)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                    Spacer()
                }
                .padding(.horizontal, TarotSpacing.md)
                .padding(.top, TarotSpacing.sm)

                ScrollView(.horizontal, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(rowRanges.enumerated()), id: \.offset) { rowIdx, range in
                            HStack(spacing: 8) {
                                ForEach(range, id: \.self) { deckIdx in
                                    let alreadyChosen = session.selectedDeckIndices.contains(deckIdx)
                                    let colIdx = deckIdx % 26
                                    let staggerDelay = Double(min(colIdx, 13)) * 0.016 + Double(rowIdx) * 0.045

                                    Button {
                                        store.selectCardFromFan(deckIndex: deckIdx)
                                    } label: {
                                        ZStack(alignment: .bottomTrailing) {
                                            TarotCardBackView(
                                                compact: true,
                                                isHighlighted: false
                                            )
                                            .frame(width: 58, height: 95)
                                            .opacity(alreadyChosen ? 0.14 : (isDeckUnfurled ? 1.0 : 0.78))
                                            .scaleEffect(isDeckUnfurled ? (alreadyChosen ? 0.88 : 1.0) : 0.84)
                                            .rotationEffect(
                                                .degrees(
                                                    isDeckUnfurled
                                                        ? 0
                                                        : Double(min(colIdx, 8) - 4) * 2.6
                                                )
                                            )
                                            .offset(
                                                x: isDeckUnfurled ? 0 : -CGFloat(min(colIdx, 10)) * 18,
                                                y: isDeckUnfurled ? 0 : CGFloat(1 - rowIdx) * 14
                                            )
                                            .animation(
                                                reduceMotion
                                                    ? .none
                                                    : .spring(response: 0.52, dampingFraction: 0.78).delay(staggerDelay),
                                                value: isDeckUnfurled
                                            )

                                            if alreadyChosen {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .tarotFont(.support, weight: .bold)
                                                    .foregroundStyle(Color(rgba: palette.accentGold))
                                                    .padding(4)
                                            }
                                        }
                                    }
                                    .buttonStyle(LiquidGlassInteractiveButtonStyle(pressedScale: 0.92))
                                    .disabled(alreadyChosen)
                                    .accessibilityIdentifier("tarot.fan.card.\(deckIdx)")
                                }
                            }
                            .padding(.leading, rowIdx == 1 ? 18 : 0)
                        }
                    }
                    .padding(.horizontal, TarotSpacing.md)
                    .padding(.top, 4)
                    .padding(.bottom, TarotSpacing.md)
                }
            }
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.lg)
            .onAppear {
                triggerDeckUnfurlAnimation()
            }
            .onChange(of: session.deckDealGeneration) { _, _ in
                triggerDeckUnfurlAnimation()
            }

            // 5. Inline Reshuffle + 1-Tap Quick Intuitive Draw Controls
            HStack(spacing: TarotSpacing.sm) {
                Button {
                    store.reshuffleActiveFanDeck()
                } label: {
                    Label(
                        "\(TarotStrings.reshuffleButton.resolve(store.locale)) (×\(session.shuffleCount))",
                        systemImage: "arrow.triangle.2.circlepath"
                    )
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: false))
                .accessibilityIdentifier("tarot.ritual.reshuffle")

                Button {
                    store.quickDrawRemainingCards()
                } label: {
                    Label(TarotStrings.quickIntuitionDrawButton.resolve(store.locale), systemImage: "wand.and.stars")
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
                .accessibilityIdentifier("tarot.ritual.quickDraw")
            }
        }
    }

    private var inlineDeckEditionSwitcherBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: "rectangle.portrait.on.rectangle.portrait.angled.fill")
                        .tarotFont(.micro, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Text(TarotStrings.deckEditionCompactLabel.resolve(store.locale))
                        .tarotFont(.micro, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                }
                .padding(.trailing, 2)

                ForEach(TarotDeckEdition.allCases) { edition in
                    let isSelected = (store.preferences.deckEdition == edition)
                    Button {
                        store.setDeckEdition(edition)
                    } label: {
                        HStack(spacing: 6) {
                            TarotCardBackView(
                                compact: true,
                                isHighlighted: isSelected,
                                edition: edition
                            )
                            .frame(width: 16, height: 25)

                            Text(edition.shortName.resolve(store.locale))
                                .tarotFont(.micro, weight: isSelected ? .bold : .medium)
                                .foregroundStyle(
                                    isSelected
                                        ? Color(rgba: palette.textPrimary)
                                        : Color(rgba: palette.textSecondary)
                                )
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule(style: .continuous)
                                .fill(
                                    isSelected
                                        ? Color(rgba: palette.accentGold).opacity(0.20)
                                        : Color.white.opacity(0.05)
                                )
                                .overlay(
                                    Capsule(style: .continuous)
                                        .strokeBorder(
                                            isSelected
                                                ? Color(rgba: palette.accentGold).opacity(0.85)
                                                : Color(rgba: palette.hairlineRing),
                                            lineWidth: isSelected ? 1.25 : 0.85
                                        )
                                )
                        )
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .accessibilityIdentifier("tarot.draw.deck.\(edition.rawValue)")
                }
            }
            .padding(.horizontal, TarotSpacing.sm)
            .padding(.vertical, 6)
        }
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.draw.deckSwitcher")
    }

    private func gachaCollectedSlotTray(
        session: ActiveRitualSession,
        currentSlotIndex: Int
    ) -> some View {
        let spotlightIdx = session.focusedPositionIndex ?? session.lastFlippedPositionIndex
        let spotlightDrawn = spotlightIdx.flatMap { idx in
            session.drawnCards.first(where: { $0.positionIndex == idx })
        }
        let spotlightCard = spotlightDrawn.flatMap { TarotDeckCatalog.card(id: $0.cardId) }

        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(0..<session.spread.cardCount, id: \.self) { slotIdx in
                        gachaSlotCell(
                            session: session,
                            slotIdx: slotIdx,
                            currentSlotIndex: currentSlotIndex,
                            spotlightIdx: spotlightIdx
                        )
                    }
                }
                .padding(.horizontal, 2)
            }
            .animation(.spring(response: 0.44, dampingFraction: 0.78), value: session.drawnCards.count)

            if let spotlightDrawn, let spotlightCard {
                justFlippedSpotlightBanner(
                    session: session,
                    spotlightDrawn: spotlightDrawn,
                    spotlightCard: spotlightCard
                )
            }
        }
        .padding(TarotSpacing.sm)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.draw.tray")
    }

    @ViewBuilder
    private func gachaSlotCell(
        session: ActiveRitualSession,
        slotIdx: Int,
        currentSlotIndex: Int,
        spotlightIdx: Int?
    ) -> some View {
        let pos = session.spread.positions.indices.contains(slotIdx)
            ? session.spread.positions[slotIdx]
            : nil
        let shortRole = pos.map {
            QuestionDivinationAdvisor.plainSlotRoleTitle(
                positionKey: $0.key,
                fallback: $0.title
            ).resolve(store.locale)
        } ?? "#\(slotIdx + 1)"
        let drawnForSlot = session.drawnCards.first(where: { $0.positionIndex == slotIdx })
        let isCurrentTarget = (slotIdx == currentSlotIndex)
        let isFocused = (spotlightIdx == slotIdx && drawnForSlot != nil)

        if let drawnForSlot, let card = TarotDeckCatalog.card(id: drawnForSlot.cardId) {
            Button {
                store.revealCard(at: slotIdx)
            } label: {
                VStack(spacing: 4) {
                    Text(shortRole)
                        .tarotFont(.micro, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)
                        .multilineTextAlignment(.center)
                        .frame(width: 82, height: 28)

                    TarotFlippableCardView(
                        card: card,
                        orientation: drawnForSlot.orientation,
                        isRevealed: drawnForSlot.isRevealed,
                        locale: store.locale,
                        compact: true,
                        isFreshlyFlipped: session.lastFlippedPositionIndex == slotIdx
                    )
                    .frame(width: 64, height: 104)

                    Text(card.name.resolve(store.locale))
                        .tarotFont(.micro, weight: .bold, design: .serif)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(width: 82)

                    Text(drawnForSlot.orientation.localizedName.resolve(store.locale))
                        .tarotFont(.micro, weight: .medium)
                        .foregroundStyle(
                            drawnForSlot.orientation == .reversed
                                ? Color(rgba: palette.accentSecondary)
                                : Color(rgba: palette.accentGold)
                        )
                        .lineLimit(1)
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 7)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .fill(
                            isFocused
                                ? Color(rgba: palette.accentGold).opacity(0.14)
                                : Color.white.opacity(0.04)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                .strokeBorder(
                                    isFocused
                                        ? Color(rgba: palette.accentGold).opacity(0.75)
                                        : Color(rgba: palette.hairlineRing),
                                    lineWidth: isFocused ? 1.3 : 0.85
                                )
                        )
                )
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .transition(.asymmetric(
                insertion: .scale(scale: 0.86).combined(with: .opacity),
                removal: .opacity
            ))
            .accessibilityIdentifier("tarot.draw.tray.slot.\(slotIdx)")
        } else {
            VStack(spacing: 4) {
                Text(shortRole)
                    .tarotFont(.micro, weight: isCurrentTarget ? .bold : .medium)
                    .foregroundStyle(
                        isCurrentTarget
                            ? Color(rgba: palette.accentGold)
                            : Color(rgba: palette.textMuted)
                    )
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)
                    .multilineTextAlignment(.center)
                    .frame(width: 82, height: 28)

                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(
                            isCurrentTarget
                                ? Color(rgba: palette.accentGold).opacity(0.09)
                                : Color.white.opacity(0.025)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(
                                    isCurrentTarget
                                        ? Color(rgba: palette.accentGold).opacity(0.78)
                                        : Color(rgba: palette.hairlineRing).opacity(0.65),
                                    style: StrokeStyle(
                                        lineWidth: isCurrentTarget ? 1.3 : 0.9,
                                        dash: isCurrentTarget ? [5, 3] : [3, 4]
                                    )
                                )
                        )

                    VStack(spacing: 4) {
                        Image(systemName: isCurrentTarget ? "hand.tap.fill" : "sparkles")
                            .tarotFont(.control, weight: .semibold)
                            .foregroundStyle(
                                isCurrentTarget
                                    ? Color(rgba: palette.accentGold)
                                    : Color(rgba: palette.textMuted).opacity(0.65)
                            )
                        Text("\(slotIdx + 1)")
                            .tarotFont(.support, weight: .bold, monospacedDigits: true)
                            .foregroundStyle(
                                isCurrentTarget
                                    ? Color(rgba: palette.textPrimary)
                                    : Color(rgba: palette.textMuted)
                            )
                    }
                }
                .frame(width: 64, height: 104)

                Text(TarotStrings.slotPendingPlaceholder.resolve(store.locale))
                    .tarotFont(.micro)
                    .foregroundStyle(Color(rgba: palette.textMuted))
                    .lineLimit(1)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 7)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("tarot.draw.tray.slot.\(slotIdx)")
        }
    }

    private func justFlippedSpotlightBanner(
        session: ActiveRitualSession,
        spotlightDrawn: DrawnCard,
        spotlightCard: TarotCard
    ) -> some View {
        let posTitle: String = {
            guard session.spread.positions.indices.contains(spotlightDrawn.positionIndex) else {
                return "#\(spotlightDrawn.positionIndex + 1)"
            }
            let pos = session.spread.positions[spotlightDrawn.positionIndex]
            return QuestionDivinationAdvisor.plainSlotRoleTitle(
                positionKey: pos.key,
                fallback: pos.title
            ).resolve(store.locale)
        }()
        let plainOneLiner = spotlightCard.meaning(for: spotlightDrawn.orientation).advice.resolve(store.locale)

        return HStack(alignment: .top, spacing: 8) {
            TarotStatusPill(
                TarotStrings.justFlippedBadge.resolve(store.locale),
                tone: .positive,
                showDot: true
            )

            VStack(alignment: .leading, spacing: 2) {
                Text("\(posTitle) · \(spotlightCard.name.resolve(store.locale))（\(spotlightDrawn.orientation.localizedName.resolve(store.locale))）")
                    .tarotFont(.support, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                Text(plainOneLiner)
                    .tarotFont(.support)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                .fill(Color(rgba: palette.accentGold).opacity(0.09))
                .overlay(
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .strokeBorder(Color(rgba: palette.accentGold).opacity(0.30), lineWidth: 0.9)
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("tarot.draw.justFlippedBanner")
    }

    // MARK: - Guided Step 2 / Classic Stage 4: Gacha Showcase Strip & Direct Plain-Spoken Verdict

    private func revelationStageView(session: ActiveRitualSession) -> some View {
        let resolvedAnswer: QuestionReadingAnswer? = {
            guard let synthesis = session.synthesis else { return nil }
            if let direct = synthesis.questionAnswer {
                return direct
            }
            return QuestionDivinationAdvisor.buildQuestionAnswer(
                question: session.question,
                spread: session.spread,
                topic: session.topic,
                drawnCards: session.drawnCards,
                energyScore: synthesis.energyScore,
                dominantElement: synthesis.dominantElement,
                yesNoVerdict: synthesis.yesNoVerdict
            )
        }()

        return VStack(alignment: .leading, spacing: TarotSpacing.lg) {
            if !session.allCardsRevealed {
                questionContextBanner(session: session)

                HStack {
                    Text(TarotStrings.tapCardToFlipHint.resolve(store.locale))
                        .tarotFont(.body, weight: .medium)
                        .foregroundStyle(Color(rgba: palette.textSecondary))

                    Spacer()

                    Button {
                        store.revealAllCards()
                    } label: {
                        Label(TarotStrings.revealAllButton.resolve(store.locale), systemImage: "eye.fill")
                    }
                    .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
                    .accessibilityIdentifier("tarot.ritual.revealAll")
                }

                // Fallback interactive grid when entering with face-down cards
                drawnCardsGrid(session: session)
            }

            if session.allCardsRevealed, let synthesis = session.synthesis, let answer = resolvedAnswer {
                // Top Face-Up Gacha Showcase Strip (`tarot.reveal.slot.<idx>` unique per slot, inline focus without modal overlay)
                revealedCardsShowcaseStrip(session: session, answer: answer)

                // Direct Conclusion & Plain-Spoken Answer Hero (Zero boilerplate headers)
                questionAnswerHeroCard(answer: answer)

                if let comparison = answer.twoPathComparison {
                    twoPathComparisonCard(comparison: comparison)
                }

                plainStoryBreakdownCard(answer: answer)

                practicalActionsAndWatchOutCard(answer: answer)

                supportingCardsPlainSection(session: session, answer: answer)

                collapsibleTraditionalMechanicsSection(synthesis: synthesis)

                // Dormant AI Consultation entry: strictly invisible when `enableAIChat == false`
                if store.shouldShowAIConsultationEntry {
                    Button {
                        // Activated only when future AI consultation service is injected and enabled
                    } label: {
                        Label("AI Deep Follow-Up", systemImage: "bubble.left.and.sparkles.fill")
                    }
                    .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: false))
                    .accessibilityIdentifier("tarot.ai.chat.entry")
                }

                journalCapturePanel(session: session)
            }
        }
    }

    private func revealedCardsShowcaseStrip(
        session: ActiveRitualSession,
        answer: QuestionReadingAnswer
    ) -> some View {
        let focusedIdx = session.focusedPositionIndex ?? 0
        let focusedInsight = answer.slotInsights.first(where: { $0.positionIndex == focusedIdx })

        return VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(session.drawnCards) { drawn in
                        if let card = TarotDeckCatalog.card(id: drawn.cardId),
                           session.spread.positions.indices.contains(drawn.positionIndex)
                        {
                            let pos = session.spread.positions[drawn.positionIndex]
                            let plainRole = QuestionDivinationAdvisor.plainSlotRoleTitle(
                                positionKey: pos.key,
                                fallback: pos.title
                            ).resolve(store.locale)
                            let isFocused = (focusedIdx == drawn.positionIndex)

                            Button {
                                store.revealCard(at: drawn.positionIndex)
                            } label: {
                                VStack(spacing: 5) {
                                    Text(plainRole)
                                        .tarotFont(.micro, weight: .bold)
                                        .foregroundStyle(Color(rgba: palette.accentGold))
                                        .lineLimit(1)

                                    TarotFlippableCardView(
                                        card: card,
                                        orientation: drawn.orientation,
                                        isRevealed: drawn.isRevealed,
                                        locale: store.locale,
                                        compact: session.spread.cardCount > 2,
                                        isFreshlyFlipped: session.lastFlippedPositionIndex == drawn.positionIndex
                                    )
                                    .frame(
                                        width: session.spread.cardCount == 1 ? 124 : 80,
                                        height: session.spread.cardCount == 1 ? 204 : 132
                                    )

                                    Text(card.name.resolve(store.locale))
                                        .tarotFont(.micro, weight: .bold, design: .serif)
                                        .foregroundStyle(Color(rgba: palette.textPrimary))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.78)

                                    TarotGlassBadge(
                                        text: drawn.orientation.localizedName.resolve(store.locale),
                                        tint: drawn.orientation == .upright ? palette.accentGold : palette.accentSecondary
                                    )
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                                        .fill(
                                            isFocused
                                                ? Color(rgba: palette.accentGold).opacity(0.14)
                                                : Color.white.opacity(0.04)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                                                .strokeBorder(
                                                    isFocused
                                                        ? Color(rgba: palette.accentGold).opacity(0.82)
                                                        : Color(rgba: palette.hairlineRing),
                                                    lineWidth: isFocused ? 1.35 : 0.9
                                                )
                                        )
                                )
                            }
                            .buttonStyle(LiquidGlassInteractiveButtonStyle())
                            .accessibilityAddTraits(isFocused ? .isSelected : [])
                            .accessibilityIdentifier("tarot.reveal.slot.\(drawn.positionIndex)")
                        }
                    }
                }
                .padding(.horizontal, 2)
            }

            if let focusedInsight {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "sparkle")
                        .tarotFont(.micro, weight: .bold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .padding(.top, 2)
                    Text("\(focusedInsight.plainRoleTitle.resolve(store.locale))：\(focusedInsight.directMeaning.resolve(store.locale))")
                        .tarotFont(.support)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .fill(Color.white.opacity(0.04))
                )
            }
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.lg)
    }

    private func drawnCardsGrid(session: ActiveRitualSession) -> some View {
        LazyVGrid(
            columns: [
                GridItem(
                    .adaptive(minimum: session.spread.cardCount == 1 ? 196 : 138),
                    spacing: TarotSpacing.md
                ),
            ],
            spacing: TarotSpacing.md
        ) {
            ForEach(session.drawnCards) { drawn in
                if let card = TarotDeckCatalog.card(id: drawn.cardId),
                   session.spread.positions.indices.contains(drawn.positionIndex)
                {
                    let pos = session.spread.positions[drawn.positionIndex]
                    let plainRole = QuestionDivinationAdvisor.plainSlotRoleTitle(
                        positionKey: pos.key,
                        fallback: pos.title
                    ).resolve(store.locale)

                    Button {
                        if drawn.isRevealed {
                            store.inspectedCard = card
                        } else {
                            store.revealCard(at: drawn.positionIndex)
                        }
                    } label: {
                        VStack(spacing: 8) {
                            Text(plainRole)
                                .tarotFont(.support, weight: .bold)
                                .foregroundStyle(Color(rgba: palette.accentGold))
                                .lineLimit(1)

                            TarotFlippableCardView(
                                card: card,
                                orientation: drawn.orientation,
                                isRevealed: drawn.isRevealed,
                                locale: store.locale,
                                compact: session.spread.cardCount > 3
                            )
                            .frame(maxWidth: session.spread.cardCount == 1 ? 190 : 146)

                            if drawn.isRevealed {
                                Text(card.name.resolve(store.locale))
                                    .tarotFont(.control, weight: .bold, design: .serif)
                                    .foregroundStyle(Color(rgba: palette.textPrimary))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.82)

                                TarotGlassBadge(
                                    text: drawn.orientation.localizedName.resolve(store.locale),
                                    tint: drawn.orientation == .upright ? palette.accentGold : palette.accentSecondary
                                )
                            } else {
                                TarotStatusPill(
                                    TarotStrings.stageReveal.resolve(store.locale),
                                    tone: .gold,
                                    showDot: true
                                )
                            }
                        }
                        .padding(TarotSpacing.sm)
                        .frame(maxWidth: .infinity)
                        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityIdentifier("tarot.reveal.slot.\(drawn.positionIndex)")
                }
            }
        }
    }

    // MARK: - Direct Question-Answer Report Sections

    private func pillTone(for answerTone: QuestionAnswerTone) -> TarotPillTone {
        switch answerTone {
        case .favorable:
            return .positive
        case .cautious:
            return .caution
        case .conditional, .balancedPaths:
            return .gold
        case .optionA, .optionB:
            return .accent
        }
    }

    private func questionAnswerHeroCard(answer: QuestionReadingAnswer) -> some View {
        let tone = pillTone(for: answer.tone)
        let bars = answer.confidencePercent >= 82 ? 3 : (answer.confidencePercent >= 66 ? 2 : 1)

        return VStack(alignment: .leading, spacing: TarotSpacing.md) {
            // 1. Lead straight with the Verdict badge + confidence meter (zero filler headers)
            HStack(spacing: 10) {
                TarotStatusPill(
                    answer.conclusionBadge.resolve(store.locale),
                    tone: tone,
                    showDot: true
                )

                Spacer()

                TarotSignalMeter(
                    filledBars: bars,
                    totalBars: 3,
                    tint: answer.tone == .favorable ? palette.statusPositive : palette.accentGold
                )

                Text("\(answer.confidencePercent)%")
                    .tarotFont(.support, weight: .bold, monospacedDigits: true)
                    .foregroundStyle(Color(rgba: palette.accentGold))
            }

            // 2. Focal question text (zero meta-header clutter)
            Text("“\(answer.displayQuestion.resolve(store.locale))”")
                .tarotFont(.sectionTitle)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .fixedSize(horizontal: false, vertical: true)

            // 3. Direct Plain-Spoken Conclusion Paragraph (zero meta-header clutter)
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: answer.tone.systemImage)
                    .tarotFont(.cardTitle, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.accentGold))
                    .padding(.top, 2)

                Text(answer.directAnswer.resolve(store.locale))
                    .tarotFont(.leadBody)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(TarotSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                    .fill(Color(rgba: palette.accentGold).opacity(0.11))
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                            .strokeBorder(Color(rgba: palette.accentGold).opacity(0.34), lineWidth: 1)
                    )
            )
        }
        .padding(TarotSpacing.lg)
        .tarotGlassSurface(.hero, cornerRadius: TarotRadius.lg)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.answer.hero")
    }

    private func twoPathComparisonCard(comparison: TwoPathComparisonSummary) -> some View {
        let aWins = comparison.pathAScore >= comparison.pathBScore

        return VStack(alignment: .leading, spacing: TarotSpacing.md) {
            TarotCardHeaderBar(
                title: TarotStrings.twoPathHeader.resolve(store.locale),
                systemImage: "arrow.triangle.branch"
            )

            HStack(alignment: .top, spacing: TarotSpacing.sm) {
                pathScoreColumn(
                    title: comparison.pathATitle.resolve(store.locale),
                    score: comparison.pathAScore,
                    summary: comparison.pathASummary.resolve(store.locale),
                    isHighlighted: aWins
                )
                pathScoreColumn(
                    title: comparison.pathBTitle.resolve(store.locale),
                    score: comparison.pathBScore,
                    summary: comparison.pathBSummary.resolve(store.locale),
                    isHighlighted: !aWins
                )
            }

            Text(comparison.recommendation.resolve(store.locale))
                .tarotFont(.body, weight: .medium)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(TarotSpacing.lg)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.lg)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.answer.twoPaths")
    }

    private func pathScoreColumn(
        title: String,
        score: Int,
        summary: String,
        isHighlighted: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .tarotFont(.control, weight: .bold)
                    .foregroundStyle(isHighlighted ? Color(rgba: palette.accentGold) : Color(rgba: palette.textPrimary))
                Spacer()
                Text("\(score)%")
                    .tarotFont(.support, weight: .bold, monospacedDigits: true)
                    .foregroundStyle(isHighlighted ? Color(rgba: palette.accentGold) : Color(rgba: palette.textSecondary))
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(Color.white.opacity(0.08))
                    Capsule(style: .continuous)
                        .fill(isHighlighted ? Color(rgba: palette.accentGold) : Color(rgba: palette.accentSecondary))
                        .frame(width: max(12, proxy.size.width * CGFloat(min(100, max(10, score))) / 100.0))
                }
            }
            .frame(height: 6)

            Text(summary)
                .tarotFont(.body)
                .foregroundStyle(Color(rgba: palette.textSecondary))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(TarotSpacing.md)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                .fill(isHighlighted ? Color(rgba: palette.accentGold).opacity(0.10) : Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: TarotRadius.md, style: .continuous)
                        .strokeBorder(
                            isHighlighted ? Color(rgba: palette.accentGold).opacity(0.48) : Color(rgba: palette.hairlineRing),
                            lineWidth: isHighlighted ? 1.2 : 0.9
                        )
                )
        )
    }

    private func plainStoryBreakdownCard(answer: QuestionReadingAnswer) -> some View {
        VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            TarotCardHeaderBar(
                title: TarotStrings.storyBreakdownHeader.resolve(store.locale),
                systemImage: "sparkles.rectangle.stack.fill"
            )

            Text(answer.plainBreakdown.resolve(store.locale))
                .tarotFont(.body)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(TarotSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.lg)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.answer.breakdown")
    }

    private func practicalActionsAndWatchOutCard(answer: QuestionReadingAnswer) -> some View {
        VStack(alignment: .leading, spacing: TarotSpacing.md) {
            TarotCardHeaderBar(
                title: TarotStrings.practicalStepsHeader.resolve(store.locale),
                systemImage: "list.bullet.clipboard.fill"
            )

            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(answer.actionSteps.enumerated()), id: \.offset) { idx, step in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(idx + 1)")
                            .tarotFont(.micro, weight: .bold, monospacedDigits: true)
                            .foregroundStyle(Color(rgba: palette.canvasBottom))
                            .frame(width: 22, height: 22)
                            .background(Circle().fill(Color(rgba: palette.accentGold)))

                        Text(step.resolve(store.locale))
                            .tarotFont(.body)
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }

            Divider().overlay(Color(rgba: palette.hairlineRing))

            VStack(alignment: .leading, spacing: 8) {
                Label(
                    TarotStrings.watchOutHeader.resolve(store.locale),
                    systemImage: "exclamationmark.triangle.fill"
                )
                .tarotFont(.control, weight: .bold)
                .foregroundStyle(Color(rgba: palette.accentSecondary))

                Text(answer.watchOut.resolve(store.locale))
                    .tarotFont(.body)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "clock.fill")
                        .tarotFont(.support)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .padding(.top, 2)
                    Text(answer.timingHint.resolve(store.locale))
                        .tarotFont(.body, weight: .medium)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(TarotSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.lg)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.answer.actions")
    }

    private func supportingCardsPlainSection(
        session: ActiveRitualSession,
        answer: QuestionReadingAnswer
    ) -> some View {
        VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            Text(TarotStrings.supportingCardsHeader.resolve(store.locale))
                .tarotFont(.cardTitle)
                .foregroundStyle(Color(rgba: palette.textPrimary))

            ForEach(session.drawnCards) { drawn in
                if let card = TarotDeckCatalog.card(id: drawn.cardId),
                   session.spread.positions.indices.contains(drawn.positionIndex)
                {
                    let pos = session.spread.positions[drawn.positionIndex]
                    let slotInsight = answer.slotInsights.first(where: { $0.positionIndex == drawn.positionIndex })
                    positionInterpretationCard(
                        position: pos,
                        slotInsight: slotInsight,
                        drawn: drawn,
                        card: card,
                        topic: session.topic
                    )
                }
            }
        }
    }

    private func positionInterpretationCard(
        position: SpreadPosition,
        slotInsight: CardSlotPlainInsight?,
        drawn: DrawnCard,
        card: TarotCard,
        topic: ReadingTopic
    ) -> some View {
        let meaning = card.meaning(for: drawn.orientation)
        let keywords = card.keywords(for: drawn.orientation).resolve(store.locale)
        let roleLabel = slotInsight?.plainRoleTitle.resolve(store.locale)
            ?? QuestionDivinationAdvisor.plainSlotRoleTitle(positionKey: position.key, fallback: position.title).resolve(store.locale)
        let directMeaning = slotInsight?.directMeaning.resolve(store.locale)
            ?? meaning.focusText(for: topic).resolve(store.locale)
        let tipText = slotInsight?.practicalTip.resolve(store.locale)
            ?? meaning.advice.resolve(store.locale)

        return VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            HStack(alignment: .top, spacing: TarotSpacing.md) {
                ProceduralTarotCardFaceView(
                    card: card,
                    orientation: drawn.orientation,
                    locale: store.locale,
                    compact: true
                )
                .frame(width: 68, height: 112)

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(roleLabel)
                            .tarotFont(.micro, weight: .bold)
                            .foregroundStyle(Color(rgba: palette.accentGold))
                        Spacer(minLength: 4)
                        TarotGlassBadge(
                            text: drawn.orientation.localizedName.resolve(store.locale),
                            tint: drawn.orientation == .upright ? palette.accentGold : palette.accentSecondary
                        )
                    }

                    Text("\(card.roman) · \(card.name.resolve(store.locale))")
                        .tarotFont(.cardTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)

                    Text(keywords.joined(separator: " · "))
                        .tarotFont(.micro, weight: .medium)
                        .foregroundStyle(Color(rgba: palette.elementTint(for: card.element)))
                        .lineLimit(1)

                    Text(directMeaning)
                        .tarotFont(.body)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    if !tipText.isEmpty && !directMeaning.contains(tipText) {
                        Text(tipText)
                            .tarotFont(.support)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    HStack {
                        Spacer()
                        Button {
                            store.inspectedCard = card
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "book.pages")
                                Text(TarotStrings.inspectCardWikiButton.resolve(store.locale))
                            }
                            .tarotFont(.micro, weight: .semibold)
                            .foregroundStyle(Color(rgba: palette.accentGold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(Color(rgba: palette.accentGold).opacity(0.12))
                                    .overlay(
                                        Capsule(style: .continuous)
                                            .strokeBorder(Color(rgba: palette.accentGold).opacity(0.35), lineWidth: 0.9)
                                    )
                            )
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        .accessibilityIdentifier("tarot.reveal.inspect.\(drawn.positionIndex)")
                    }
                }
            }
        }
        .padding(TarotSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.answer.cardRow.\(drawn.positionIndex)")
    }

    private func collapsibleTraditionalMechanicsSection(synthesis: SpreadSynthesis) -> some View {
        VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            Button {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                    showAdvancedMechanics.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: synthesis.dominantElement.symbolName)
                        .tarotFont(.control, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Text(TarotStrings.advancedMechanicsToggle.resolve(store.locale))
                        .tarotFont(.control, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                    Spacer()
                    Image(systemName: showAdvancedMechanics ? "chevron.up" : "chevron.down")
                        .tarotFont(.support, weight: .bold)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                }
                .padding(TarotSpacing.md)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityIdentifier("tarot.answer.advancedToggle")

            if showAdvancedMechanics {
                holisticSynthesisPanel(synthesis: synthesis)
            }
        }
    }

    private func holisticSynthesisPanel(synthesis: SpreadSynthesis) -> some View {
        let elemTint = palette.elementTint(for: synthesis.dominantElement)
        let energyBars = min(4, max(1, synthesis.energyScore / 24))

        return VStack(alignment: .leading, spacing: TarotSpacing.md) {
            TarotCardHeaderBar(
                title: TarotStrings.synthesisSectionTitle.resolve(store.locale),
                systemImage: synthesis.dominantElement.symbolName
            ) {
                HStack(spacing: 8) {
                    TarotSignalMeter(
                        filledBars: energyBars,
                        totalBars: 4,
                        tint: elemTint
                    )
                    TarotStatusPill(
                        "⚡ \(synthesis.energyScore)",
                        tone: .custom(elemTint),
                        showDot: false
                    )
                }
            }

            Text(synthesis.headline.resolve(store.locale))
                .tarotFont(.cardTitle)
                .foregroundStyle(Color(rgba: palette.textPrimary))

            Text(synthesis.narrative.resolve(store.locale))
                .tarotFont(.body)
                .foregroundStyle(Color(rgba: palette.textSecondary))
                .fixedSize(horizontal: false, vertical: true)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(TarotElement.allCases) { elem in
                        let count = synthesis.elementCounts[elem.rawValue, default: 0]
                        if count > 0 {
                            TarotGlassBadge(
                                text: "\(elem.localizedName.resolve(store.locale)) ×\(count)",
                                systemImage: elem.symbolName,
                                tint: palette.elementTint(for: elem)
                            )
                        }
                    }
                }
            }
        }
        .padding(TarotSpacing.lg)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.lg)
    }

    private func journalCapturePanel(session: ActiveRitualSession) -> some View {
        VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MoodTag.allCases) { mood in
                        let isChosen = selectedMood == mood
                        Button {
                            isTextFieldFocused = false
                            selectedMood = mood
                            _ = store.saveActiveRitualToJournal(note: journalDraftNote, mood: mood)
                        } label: {
                            Text("\(mood.emoji) \(mood.localizedName.resolve(store.locale))")
                                .tarotFont(.support, weight: .medium)
                                .foregroundStyle(isChosen ? Color(rgba: palette.canvasBottom) : Color(rgba: palette.textPrimary))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(
                                    Capsule().fill(isChosen ? Color(rgba: palette.accentGold) : Color.white.opacity(0.08))
                                )
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        .accessibilityIdentifier("tarot.ritual.mood.\(mood.rawValue)")
                    }
                }
            }

            TextField(
                TarotStrings.journalNotePlaceholder.resolve(store.locale),
                text: $journalDraftNote,
                axis: .vertical
            )
            .lineLimit(2...4)
            .focused($isTextFieldFocused)
            .textFieldStyle(.plain)
            .tarotFont(.body)
            .foregroundStyle(Color(rgba: palette.textPrimary))
            .padding(TarotSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                    .fill(Color.white.opacity(0.05))
            )

            HStack(spacing: TarotSpacing.sm) {
                if session.savedReadingId != nil {
                    TarotGlassBadge(
                        text: TarotStrings.savedBadge.resolve(store.locale),
                        systemImage: "checkmark.seal.fill"
                    )
                }

                Spacer()

                Button {
                    isTextFieldFocused = false
                    _ = store.saveActiveRitualToJournal(note: journalDraftNote, mood: selectedMood)
                } label: {
                    Label(TarotStrings.saveToJournalButton.resolve(store.locale), systemImage: "square.and.arrow.down")
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: false))
                .accessibilityIdentifier("tarot.ritual.saveJournal")

                Button {
                    isTextFieldFocused = false
                    if session.savedReadingId == nil {
                        _ = store.saveActiveRitualToJournal(note: journalDraftNote, mood: selectedMood)
                    }
                    store.dismissRitual()
                } label: {
                    Label(TarotStrings.askAnotherQuestionButton.resolve(store.locale), systemImage: "plus.bubble.fill")
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
                .accessibilityIdentifier("tarot.ritual.askAnother")
            }
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
    }

    private func activeSlotAttributedPrompt(prefix: String, role: String) -> AttributedString {
        var combined = AttributedString(prefix + " ")
        combined.foregroundColor = Color(rgba: palette.textSecondary)
        var rolePart = AttributedString(role)
        rolePart.foregroundColor = Color(rgba: palette.accentGold)
        rolePart.inlinePresentationIntent = .stronglyEmphasized
        combined.append(rolePart)
        return combined
    }
}

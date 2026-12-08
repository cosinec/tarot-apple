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
    @FocusState private var isTextFieldFocused: Bool
    @Namespace private var ritualStageNamespace
    @Environment(\.tarotPalette) private var palette

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some View {
        ZStack {
            NebulaStarfieldBackground(palette: palette)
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
                    .font(.subheadline.weight(.bold))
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

            TarotStatusPill(
                session.isGuidedQuestionFlow
                    ? (session.stage == .revelation ? "2 / 2" : "1 / 2")
                    : "\(session.stage.rawValue + 1) / \(RitualStage.allCases.count)",
                tone: .neutral,
                showDot: false
            )
        }
        .animation(.spring(response: 0.28, dampingFraction: 0.84), value: session.stage)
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
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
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
                                .matchedGeometryEffect(id: "tarot.ritual.guided.pill", in: ritualStageNamespace)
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
                    .font(.system(size: 11.5, weight: .medium, design: .rounded))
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
                                .matchedGeometryEffect(id: "tarot.ritual.stage.pill", in: ritualStageNamespace)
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
                Text(TarotStrings.yourQuestionHeader.resolve(store.locale))
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(Color(rgba: palette.textMuted))
                Spacer()
                Text("\(session.spread.cardCount) Cards")
                    .font(.system(.caption2, design: .monospaced).weight(.semibold))
                    .foregroundStyle(Color(rgba: palette.accentGold))
            }

            Text("“\(resolvedDisplayQuestion(for: session))”")
                .font(.system(.headline, design: .serif).weight(.bold))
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
                    .font(.system(.title, design: .serif).weight(.bold))
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                Text(session.spread.description.resolve(store.locale))
                    .font(.system(.subheadline, design: .rounded))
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
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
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
                .font(.system(.body, design: .rounded))
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .padding(TarotSpacing.md)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

                Text(TarotStrings.inspirationPromptsLabel.resolve(store.locale))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color(rgba: palette.accentGold))

                ForEach(TarotSpreadsRegistry.suggestedPrompts(for: session.topic, locale: store.locale), id: \.self) { suggestion in
                    Button {
                        isTextFieldFocused = false
                        store.updateRitualQuestion(suggestion)
                    } label: {
                        HStack {
                            Image(systemName: "sparkle")
                                .font(.caption2)
                                .foregroundStyle(Color(rgba: palette.accentGold))
                            Text(suggestion)
                                .font(.system(.caption, design: .rounded))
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
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                    Spacer()
                    Text("\(Int((session.cutRatio * 78).rounded())) / 78")
                        .font(.system(.caption, design: .monospaced).weight(.semibold))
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

    // MARK: - Guided Step 1 / Classic Stage 3: Spacious 78-Card Celestial Selection Table

    private func fanDrawStageView(session: ActiveRitualSession) -> some View {
        let currentSlotIndex = session.selectedDeckIndices.count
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
            questionContextBanner(session: session)

            // Active Slot Guidance & Progress Tray
            VStack(spacing: 12) {
                if let activePos {
                    let plainRole = QuestionDivinationAdvisor.plainSlotRoleTitle(
                        positionKey: activePos.key,
                        fallback: activePos.title
                    ).resolve(store.locale)

                    HStack(spacing: 10) {
                        TarotProgressRing(
                            progress: Double(currentSlotIndex) / Double(max(1, session.spread.cardCount)),
                            size: 24,
                            lineWidth: 2.6,
                            tint: palette.accentGold
                        )
                        TarotStatusPill(
                            "\(currentSlotIndex + 1) / \(session.spread.cardCount) · \(plainRole)",
                            tone: .gold,
                            showDot: true
                        )
                    }

                    Text("\(TarotStrings.currentSlotPromptPrefix.resolve(store.locale))\(plainRole)")
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .multilineTextAlignment(.center)
                }

                // Visual slot tray with plain role labels
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(session.spread.positions) { pos in
                            let filled = pos.index < session.selectedDeckIndices.count
                            let isCurrent = pos.index == currentSlotIndex
                            let slotRole = QuestionDivinationAdvisor.plainSlotRoleTitle(
                                positionKey: pos.key,
                                fallback: pos.title
                            ).resolve(store.locale)

                            HStack(spacing: 6) {
                                Image(systemName: filled ? "checkmark.circle.fill" : (isCurrent ? "sparkle" : "circle.dashed"))
                                    .font(.caption2.weight(.bold))
                                Text("\(pos.index + 1). \(slotRole)")
                                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(
                                filled
                                    ? Color(rgba: palette.canvasBottom)
                                    : (isCurrent ? Color(rgba: palette.accentGold) : Color(rgba: palette.textMuted))
                            )
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(
                                        filled
                                            ? Color(rgba: palette.accentGold)
                                            : (isCurrent ? Color(rgba: palette.accentGold).opacity(0.14) : Color.white.opacity(0.05))
                                    )
                                    .overlay(
                                        Capsule(style: .continuous)
                                            .strokeBorder(
                                                isCurrent
                                                    ? Color(rgba: palette.accentGold).opacity(0.75)
                                                    : Color(rgba: palette.hairlineRing),
                                                lineWidth: isCurrent ? 1.2 : 0.8
                                            )
                                    )
                            )
                        }
                    }
                }
            }
            .padding(TarotSpacing.md)
            .frame(maxWidth: .infinity)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

            // Non-overlapping 3-Tray × 26-Card = 78-Card Celestial Selection Table
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "hand.draw")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Text(
                        LocalizedText(
                            zhCN: "左右滑动牌桌 · 78 张牌平铺展开，凭第一直觉点选",
                            zhTW: "左右滑動牌桌 · 78 張牌平鋪展開，憑第一直覺點選",
                            en: "Swipe across all 78 cards — tap whichever draws your eye first"
                        ).resolve(store.locale)
                    )
                    .font(.system(size: 11.5, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.textSecondary))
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
                                    Button {
                                        store.selectCardFromFan(deckIndex: deckIdx)
                                    } label: {
                                        ZStack(alignment: .bottomTrailing) {
                                            TarotCardBackView(
                                                compact: true,
                                                isHighlighted: !alreadyChosen && ((deckIdx + rowIdx).isMultiple(of: 5))
                                            )
                                            .frame(width: 58, height: 95)
                                            .opacity(alreadyChosen ? 0.16 : 1.0)
                                            .scaleEffect(alreadyChosen ? 0.90 : 1.0)

                                            if alreadyChosen {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .font(.caption.weight(.bold))
                                                    .foregroundStyle(Color(rgba: palette.accentGold))
                                                    .padding(4)
                                            }
                                        }
                                    }
                                    .buttonStyle(LiquidGlassInteractiveButtonStyle(pressedScale: 0.93))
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

            // Inline Reshuffle + 1-Tap Quick Intuitive Draw Controls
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

    // MARK: - Guided Step 2 / Classic Stage 4: 3D Reveal & Question-Anchored Direct Answer Report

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
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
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

                // Interactive Drawn Cards Board right at the top before all cards are flipped
                drawnCardsGrid(session: session)
            }

            // Once all cards are revealed, lead directly with the User's Question, Direct Answer, Story Breakdown & Practical Advice!
            if session.allCardsRevealed, let synthesis = session.synthesis, let answer = resolvedAnswer {
                questionAnswerHeroCard(answer: answer)

                if let comparison = answer.twoPathComparison {
                    twoPathComparisonCard(comparison: comparison)
                }

                plainStoryBreakdownCard(answer: answer)

                practicalActionsAndWatchOutCard(answer: answer)

                drawnCardsGrid(session: session)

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
                                .font(.system(.caption, design: .rounded).weight(.bold))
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
                                    .font(.system(.caption, design: .serif).weight(.bold))
                                    .foregroundStyle(Color(rgba: palette.textPrimary))
                                    .lineLimit(1)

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
            // Question block
            VStack(alignment: .leading, spacing: 4) {
                Text(TarotStrings.yourQuestionHeader.resolve(store.locale))
                    .font(.system(.caption, design: .rounded).weight(.bold))
                    .foregroundStyle(Color(rgba: palette.accentGold))

                Text("“\(answer.displayQuestion.resolve(store.locale))”")
                    .font(.system(.title3, design: .serif).weight(.bold))
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Divider().overlay(Color(rgba: palette.hairlineRing))

            // Verdict badge + confidence meter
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
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(Color(rgba: palette.accentGold))
            }

            // Direct Plain-Language Answer Paragraph
            VStack(alignment: .leading, spacing: 6) {
                Label(
                    TarotStrings.directAnswerHeader.resolve(store.locale),
                    systemImage: answer.tone.systemImage
                )
                .font(.system(.caption, design: .rounded).weight(.bold))
                .foregroundStyle(Color(rgba: palette.accentGold))

                Text(answer.directAnswer.resolve(store.locale))
                    .font(.system(.body, design: .rounded).weight(.medium))
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .lineSpacing(4)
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
                .font(.system(.subheadline, design: .rounded).weight(.medium))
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
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                    .foregroundStyle(isHighlighted ? Color(rgba: palette.accentGold) : Color(rgba: palette.textPrimary))
                Spacer()
                Text("\(score)%")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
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
                .font(.system(.caption, design: .rounded))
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
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .lineSpacing(4)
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
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                            .foregroundStyle(Color(rgba: palette.canvasBottom))
                            .frame(width: 22, height: 22)
                            .background(Circle().fill(Color(rgba: palette.accentGold)))

                        Text(step.resolve(store.locale))
                            .font(.system(.subheadline, design: .rounded))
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
                .font(.system(.caption, design: .rounded).weight(.bold))
                .foregroundStyle(Color(rgba: palette.accentSecondary))

                Text(answer.watchOut.resolve(store.locale))
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "clock.fill")
                        .font(.caption2)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .padding(.top, 2)
                    Text(answer.timingHint.resolve(store.locale))
                        .font(.system(.caption, design: .rounded).weight(.medium))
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
                .font(.system(.subheadline, design: .serif).weight(.bold))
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

        return Button {
            store.inspectedCard = card
        } label: {
            VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                HStack {
                    Text(roleLabel)
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Spacer()
                    Text("\(card.roman) · \(card.name.resolve(store.locale)) (\(drawn.orientation.localizedName.resolve(store.locale)))")
                        .font(.system(.subheadline, design: .serif).weight(.bold))
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                }

                HStack(spacing: 6) {
                    ForEach(keywords, id: \.self) { kw in
                        TarotGlassBadge(
                            text: kw,
                            tint: palette.elementTint(for: card.element)
                        )
                    }
                }

                Text(directMeaning)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .multilineTextAlignment(.leading)

                Text(tipText)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .multilineTextAlignment(.leading)
            }
            .padding(TarotSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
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
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Text(TarotStrings.advancedMechanicsToggle.resolve(store.locale))
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                    Spacer()
                    Image(systemName: showAdvancedMechanics ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.bold))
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
                .font(.system(.headline, design: .serif).weight(.bold))
                .foregroundStyle(Color(rgba: palette.textPrimary))

            Text(synthesis.narrative.resolve(store.locale))
                .font(.system(.caption, design: .rounded))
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
                                .font(.system(.caption, design: .rounded).weight(.medium))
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
            .font(.system(.subheadline, design: .rounded))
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
}

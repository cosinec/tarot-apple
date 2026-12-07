import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Full-screen 4-stage interactive Tarot reading ritual: Intention → Shuffle & Cut → 78-Card Fan Draw → 3D Reveal & Synthesis.
public struct RitualExperienceView: View {
    @Bindable var store: TarotAppStore
    @State private var journalDraftNote: String = ""
    @State private var selectedMood: MoodTag?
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
                }
            }
        }
    }

    private func ritualHeader(session: ActiveRitualSession) -> some View {
        HStack(spacing: TarotSpacing.sm) {
            Button {
                store.dismissRitual()
            } label: {
                Image(systemName: "xmark")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .frame(width: 34, height: 34)
                    .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("tarot.ritual.close")

            Spacer()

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

            Spacer()

            TarotStatusPill(
                "\(session.stage.rawValue + 1) / \(RitualStage.allCases.count)",
                tone: .neutral,
                showDot: false
            )
        }
        .animation(.spring(response: 0.28, dampingFraction: 0.84), value: session.stage)
    }

    // MARK: - Stage 1: Intention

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

            // Topic selection
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ReadingTopic.allCases) { topic in
                        let selected = session.topic == topic
                        Button {
                            store.updateRitualTopic(topic)
                        } label: {
                            Label(topic.localizedName.resolve(store.locale), systemImage: topic.systemImage)
                                .font(.system(.caption, design: .rounded).weight(.semibold))
                                .foregroundStyle(selected ? Color(rgba: palette.canvasBottom) : Color(rgba: palette.textPrimary))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule().fill(selected ? Color(rgba: palette.accentGold) : Color.white.opacity(0.08))
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Question input + inspiration prompts
            VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                TextField(
                    TarotStrings.questionPlaceholder.resolve(store.locale),
                    text: Binding(
                        get: { session.question },
                        set: { store.updateRitualQuestion($0) }
                    ),
                    axis: .vertical
                )
                .lineLimit(2...4)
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
                        store.updateRitualQuestion(suggestion)
                    } label: {
                        HStack {
                            Image(systemName: "sparkle")
                                .font(.caption2)
                                .foregroundStyle(Color(rgba: palette.accentGold))
                            Text(suggestion)
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(Color(rgba: palette.textSecondary))
                                .multilineTextAlignment(.leading)
                            Spacer()
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .tarotGlassSurface(.card, cornerRadius: TarotRadius.sm)
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack {
                Spacer()
                Button {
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

    // MARK: - Stage 2: Shuffle & Cut

    private func shuffleAndCutStageView(session: ActiveRitualSession) -> some View {
        VStack(spacing: TarotSpacing.lg) {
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
            .frame(height: 265)
            .onTapGesture {
                store.performRitualShuffle()
            }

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

    // MARK: - Stage 3: 78-Card Star Fan Draw

    private func fanDrawStageView(session: ActiveRitualSession) -> some View {
        let currentSlotIndex = session.selectedDeckIndices.count
        let activePos = session.spread.positions.indices.contains(currentSlotIndex)
            ? session.spread.positions[currentSlotIndex]
            : nil

        return VStack(spacing: TarotSpacing.lg) {
            VStack(spacing: 10) {
                if let activePos {
                    HStack(spacing: 10) {
                        TarotProgressRing(
                            progress: Double(currentSlotIndex) / Double(max(1, session.spread.cardCount)),
                            size: 22,
                            lineWidth: 2.5,
                            tint: palette.accentGold
                        )
                        TarotStatusPill(
                            "\(currentSlotIndex + 1) / \(session.spread.cardCount) · \(activePos.title.resolve(store.locale))",
                            tone: .gold,
                            showDot: false
                        )
                    }
                    Text(activePos.description.resolve(store.locale))
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .multilineTextAlignment(.center)
                }

                // Slot progress indicators
                HStack(spacing: 8) {
                    ForEach(session.spread.positions) { pos in
                        let filled = pos.index < session.selectedDeckIndices.count
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(filled ? Color(rgba: palette.accentGold) : Color.white.opacity(0.10))
                            .frame(width: 24, height: 36)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .strokeBorder(Color(rgba: palette.accentGold).opacity(0.5), lineWidth: 1)
                            )
                    }
                }
                .padding(.top, 4)
            }
            .padding(TarotSpacing.md)
            .frame(maxWidth: .infinity)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

            // Horizontally scrollable 78-card celestial arc fan
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: -26) {
                    ForEach(0..<session.shuffledDeck.count, id: \.self) { deckIdx in
                        let alreadyChosen = session.selectedDeckIndices.contains(deckIdx)
                        let normalized = (Double(deckIdx) / 77.0) - 0.5
                        let tiltDegrees = normalized * 22.0
                        let arcLift = abs(normalized) * 18.0

                        Button {
                            store.selectCardFromFan(deckIndex: deckIdx)
                        } label: {
                            TarotCardBackView(compact: true, isHighlighted: !alreadyChosen && deckIdx.isMultiple(of: 7))
                                .frame(width: 74, height: 122)
                                .opacity(alreadyChosen ? 0.14 : 1.0)
                                .offset(y: alreadyChosen ? -28 : CGFloat(arcLift))
                                .rotationEffect(.degrees(tiltDegrees))
                        }
                        .buttonStyle(.plain)
                        .disabled(alreadyChosen)
                    }
                }
                .padding(.horizontal, 36)
                .padding(.vertical, 34)
            }
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.lg)

            Button {
                store.quickDrawRemainingCards()
            } label: {
                Label(TarotStrings.quickIntuitionDrawButton.resolve(store.locale), systemImage: "wand.and.stars")
            }
            .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
            .accessibilityIdentifier("tarot.ritual.quickDraw")
        }
    }

    // MARK: - Stage 4: 3D Card Reveal & Elemental Dignity Synthesis

    private func revelationStageView(session: ActiveRitualSession) -> some View {
        VStack(alignment: .leading, spacing: TarotSpacing.lg) {
            HStack {
                Text(
                    session.allCardsRevealed
                        ? session.spread.name.resolve(store.locale)
                        : TarotStrings.tapCardToFlipHint.resolve(store.locale)
                )
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(Color(rgba: palette.textSecondary))

                Spacer()

                if !session.allCardsRevealed {
                    Button {
                        store.revealAllCards()
                    } label: {
                        Label(TarotStrings.revealAllButton.resolve(store.locale), systemImage: "eye.fill")
                    }
                    .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
                    .accessibilityIdentifier("tarot.ritual.revealAll")
                }
            }

            // Responsive spread cards board
            LazyVGrid(
                columns: [
                    GridItem(
                        .adaptive(minimum: session.spread.cardCount == 1 ? 200 : 142),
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
                        VStack(spacing: 8) {
                            Text(pos.title.resolve(store.locale))
                                .font(.system(.caption, design: .rounded).weight(.semibold))
                                .foregroundStyle(Color(rgba: palette.accentGold))
                                .lineLimit(1)

                            TarotFlippableCardView(
                                card: card,
                                orientation: drawn.orientation,
                                isRevealed: drawn.isRevealed,
                                locale: store.locale,
                                compact: session.spread.cardCount > 3
                            )
                            .frame(maxWidth: session.spread.cardCount == 1 ? 210 : 156)
                            .rotationEffect(pos.isCrossed ? .degrees(-8) : .zero)
                            .onTapGesture {
                                if drawn.isRevealed {
                                    store.inspectedCard = card
                                } else {
                                    store.revealCard(at: drawn.positionIndex)
                                }
                            }

                            if drawn.isRevealed {
                                TarotGlassBadge(
                                    text: drawn.orientation.localizedName.resolve(store.locale),
                                    tint: drawn.orientation == .upright ? palette.accentGold : palette.accentSecondary
                                )
                            }
                        }
                        .padding(TarotSpacing.sm)
                        .frame(maxWidth: .infinity)
                        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
                    }
                }
            }

            if session.allCardsRevealed, let synthesis = session.synthesis {
                if let verdict = synthesis.yesNoVerdict {
                    yesNoVerdictPanel(verdict: verdict)
                }

                holisticSynthesisPanel(synthesis: synthesis)

                // Detailed per-position meanings
                ForEach(session.drawnCards) { drawn in
                    if let card = TarotDeckCatalog.card(id: drawn.cardId),
                       session.spread.positions.indices.contains(drawn.positionIndex)
                    {
                        let pos = session.spread.positions[drawn.positionIndex]
                        positionInterpretationCard(
                            position: pos,
                            drawn: drawn,
                            card: card,
                            topic: session.topic
                        )
                    }
                }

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

    private func yesNoVerdictPanel(verdict: YesNoVerdict) -> some View {
        let tone: TarotPillTone = {
            switch verdict.answer {
            case .yes: return .positive
            case .no: return .caution
            case .neutral: return .accent
            }
        }()
        let meterBars = verdict.confidence >= 80 ? 3 : (verdict.confidence >= 60 ? 2 : 1)

        return VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            TarotCardHeaderBar(
                title: verdict.answer.localizedName.resolve(store.locale),
                systemImage: "sparkles"
            ) {
                HStack(spacing: 8) {
                    TarotSignalMeter(
                        filledBars: meterBars,
                        totalBars: 3,
                        tint: verdict.answer == .yes ? palette.statusPositive : palette.accentGold
                    )
                    TarotStatusPill("\(verdict.confidence)%", tone: tone, showDot: true)
                }
            }
            Text(verdict.rationale.resolve(store.locale))
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Color(rgba: palette.textPrimary))
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.hero, cornerRadius: TarotRadius.md)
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
                .font(.system(.title3, design: .serif).weight(.bold))
                .foregroundStyle(Color(rgba: palette.textPrimary))

            Text(synthesis.narrative.resolve(store.locale))
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Color(rgba: palette.textSecondary))
                .fixedSize(horizontal: false, vertical: true)

            // Elemental distribution chips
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

            VStack(alignment: .leading, spacing: 6) {
                Text(TarotStrings.actionAdviceTitle.resolve(store.locale))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color(rgba: palette.accentGold))
                Text(synthesis.actionGuidance.resolve(store.locale))
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(Color(rgba: palette.textPrimary))
            }
            .padding(TarotSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                    .fill(Color(rgba: palette.accentGold).opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                            .strokeBorder(Color(rgba: palette.accentGold).opacity(0.32), lineWidth: 1)
                    )
            )
        }
        .padding(TarotSpacing.lg)
        .tarotGlassSurface(.hero, cornerRadius: TarotRadius.lg)
    }

    private func positionInterpretationCard(
        position: SpreadPosition,
        drawn: DrawnCard,
        card: TarotCard,
        topic: ReadingTopic
    ) -> some View {
        let meaning = card.meaning(for: drawn.orientation)
        let keywords = card.keywords(for: drawn.orientation).resolve(store.locale)

        return Button {
            store.inspectedCard = card
        } label: {
            VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                HStack {
                    Text(position.title.resolve(store.locale))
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

                Text(meaning.focusText(for: topic).resolve(store.locale))
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .multilineTextAlignment(.leading)

                Text(meaning.advice.resolve(store.locale))
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .multilineTextAlignment(.leading)
            }
            .padding(TarotSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        }
        .buttonStyle(.plain)
    }

    private func journalCapturePanel(session: ActiveRitualSession) -> some View {
        VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            HStack(spacing: 8) {
                ForEach(MoodTag.allCases) { mood in
                    let isChosen = selectedMood == mood
                    Button {
                        selectedMood = mood
                        _ = store.saveActiveRitualToJournal(note: journalDraftNote, mood: mood)
                    } label: {
                        Text("\(mood.emoji) \(mood.localizedName.resolve(store.locale))")
                            .font(.system(.caption, design: .rounded).weight(.medium))
                            .foregroundStyle(isChosen ? Color(rgba: palette.canvasBottom) : Color(rgba: palette.textPrimary))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(
                                Capsule().fill(isChosen ? Color(rgba: palette.accentGold) : Color.white.opacity(0.08))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            TextField(
                TarotStrings.journalNotePlaceholder.resolve(store.locale),
                text: $journalDraftNote,
                axis: .vertical
            )
            .lineLimit(2...4)
            .textFieldStyle(.plain)
            .font(.system(.subheadline, design: .rounded))
            .foregroundStyle(Color(rgba: palette.textPrimary))
            .padding(TarotSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                    .fill(Color.white.opacity(0.05))
            )

            HStack {
                if session.savedReadingId != nil {
                    TarotGlassBadge(
                        text: TarotStrings.savedBadge.resolve(store.locale),
                        systemImage: "checkmark.seal.fill"
                    )
                }
                Spacer()
                Button {
                    _ = store.saveActiveRitualToJournal(note: journalDraftNote, mood: selectedMood)
                } label: {
                    Label(TarotStrings.saveToJournalButton.resolve(store.locale), systemImage: "square.and.arrow.down")
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
            }
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
    }
}

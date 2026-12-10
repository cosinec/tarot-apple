import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Full-screen interactive Tarot reading experience supporting both the 2-step Guided Question Flow and the 4-stage Classic Ritual.
public struct RitualExperienceView: View {
    private enum CeremonyFlightPhase: Equatable {
        case idle
        case liftingFromCanvas
        case flippingAtCenter
        case flyingIntoGroup
    }

    private struct ActiveCardFlipCeremony: Equatable {
        let ceremonyId: UUID
        let deckIndex: Int
        let targetSlotIndex: Int
        let drawnCard: DrawnCard
        let card: TarotCard
        let slotBadgeTitle: String
        let slotPromptQuestion: String
    }

    @Bindable var store: TarotAppStore
    @Namespace private var cardFlightNamespace
    @State private var journalDraftNote: String = ""
    @State private var selectedMood: MoodTag?
    @State private var showAdvancedMechanics: Bool = false
    @State private var isDeckUnfurled: Bool = true
    @State private var activeFlipCeremony: ActiveCardFlipCeremony?
    @State private var ceremonyPhase: CeremonyFlightPhase = .idle
    @State private var ceremonyFlipDegrees: Double = 0
    @State private var flipCeremonyTask: Task<Void, Never>?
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
                if session.stage == .fanDraw {
                    dedicatedCardDrawSanctuary(session: session)
                        .transition(.opacity)
                } else {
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
                                    EmptyView()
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
                    .transition(.opacity)
                }
            }
        }
        .onDisappear {
            cancelActiveFlipCeremony()
        }
    }

    private func cancelActiveFlipCeremony() {
        flipCeremonyTask?.cancel()
        flipCeremonyTask = nil
        activeFlipCeremony = nil
        ceremonyPhase = .idle
        ceremonyFlipDegrees = 0
    }

    private func resolvedSlotBadgeTitle(session: ActiveRitualSession, positionIndex: Int) -> String {
        if let generated = session.promptPlan.slotPrompt(at: positionIndex) {
            return generated.badgeLabel.resolve(store.locale)
        }
        if session.spread.positions.indices.contains(positionIndex) {
            let pos = session.spread.positions[positionIndex]
            return QuestionDivinationAdvisor.plainSlotRoleTitle(
                positionKey: pos.key,
                fallback: pos.title
            ).resolve(store.locale)
        }
        return "#\(positionIndex + 1)"
    }

    // MARK: - Header

    private func ritualHeader(session: ActiveRitualSession) -> some View {
        HStack(spacing: TarotSpacing.sm) {
            Button {
                isTextFieldFocused = false
                cancelActiveFlipCeremony()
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

    // MARK: - Guided Step 1 / Classic Stage 3: Dedicated Full-Screen 2D Omni-Directional Card-Drawing Sanctuary

    private static let centerOutColumnOrder: [Int] = [6, 5, 7, 4, 8, 3, 9, 2, 10, 1, 11, 0, 12]

    /// Maps each `(row, col)` cell in the 6x13 2D star field to a unique `0..<78` deck index,
    /// placing `0...12` and `26...38` along the center-visible bands (`row 2` and `row 3`) while radiating outward across all 6 rows.
    private func sanctuaryGridDeckIndex(row: Int, col: Int, totalCount: Int) -> Int? {
        guard totalCount > 0 else { return nil }
        guard let colRank = Self.centerOutColumnOrder.firstIndex(of: col) else { return nil }
        let bandStart: Int
        switch row {
        case 2: bandStart = 0
        case 1: bandStart = 13
        case 3: bandStart = 26
        case 4: bandStart = 39
        case 0: bandStart = 52
        case 5: bandStart = 65
        default: return nil
        }
        let candidate = bandStart + colRank
        return candidate < totalCount ? candidate : nil
    }

    private func triggerDeckUnfurlAnimation() {
        if reduceMotion || ProcessInfo.processInfo.environment["TAROT_SNAPSHOT_OUT_DIR"] != nil {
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

    private func handleSanctuaryCardTap(
        deckIndex: Int,
        session: ActiveRitualSession,
        scrollToSlot: @escaping (Int) -> Void
    ) {
        guard !session.isAwaitingFinalRevealTransition else { return }
        let targetSlotIndex = session.drawnCards.count
        guard targetSlotIndex < session.spread.cardCount else { return }

        let generatedPrompt = session.promptPlan.slotPrompt(at: targetSlotIndex)
        let badgeTitle = generatedPrompt?.badgeLabel.resolve(store.locale)
            ?? resolvedSlotBadgeTitle(session: session, positionIndex: targetSlotIndex)
        let promptQuestion = generatedPrompt?.promptQuestion.resolve(store.locale)
            ?? badgeTitle

        guard let drawn = store.selectCardFromFan(
            deckIndex: deckIndex,
            deferCompletion: !reduceMotion
        ),
            let card = TarotDeckCatalog.card(id: drawn.cardId)
        else {
            return
        }

        scrollToSlot(targetSlotIndex)

        if reduceMotion {
            if store.activeRitual?.isAwaitingFinalRevealTransition == true {
                store.finishDeferredFanDrawIfReady()
            }
            return
        }

        flipCeremonyTask?.cancel()
        let ceremonyId = UUID()
        ceremonyFlipDegrees = 0
        ceremonyPhase = .liftingFromCanvas
        activeFlipCeremony = ActiveCardFlipCeremony(
            ceremonyId: ceremonyId,
            deckIndex: deckIndex,
            targetSlotIndex: targetSlotIndex,
            drawnCard: drawn,
            card: card,
            slotBadgeTitle: badgeTitle,
            slotPromptQuestion: promptQuestion
        )

        flipCeremonyTask = Task { @MainActor in
            await Task.yield()
            guard !Task.isCancelled, activeFlipCeremony?.ceremonyId == ceremonyId else { return }

            withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                ceremonyPhase = .flippingAtCenter
            }
            withAnimation(.spring(response: 0.56, dampingFraction: 0.78)) {
                ceremonyFlipDegrees = 180.0
            }

            try? await Task.sleep(for: .milliseconds(620))
            guard !Task.isCancelled, activeFlipCeremony?.ceremonyId == ceremonyId else { return }

            store.triggerCardLandInGroupHaptic()
            withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                ceremonyPhase = .flyingIntoGroup
            }

            try? await Task.sleep(for: .milliseconds(370))
            guard !Task.isCancelled, activeFlipCeremony?.ceremonyId == ceremonyId else { return }

            withAnimation(.easeOut(duration: 0.16)) {
                activeFlipCeremony = nil
                ceremonyPhase = .idle
                ceremonyFlipDegrees = 0
            }

            if store.activeRitual?.isAwaitingFinalRevealTransition == true {
                withAnimation(.spring(response: 0.40, dampingFraction: 0.86)) {
                    store.finishDeferredFanDrawIfReady()
                }
            }
        }
    }

    private func dedicatedCardDrawSanctuary(session: ActiveRitualSession) -> some View {
        let currentSlotIndex = min(session.drawnCards.count, max(0, session.spread.cardCount - 1))

        return ScrollViewReader { trayProxy in
            ZStack {
                // 1. Ambient Sacred Astrolabe & Starlight Canvas Backdrop
                sanctuaryAstrolabeBackdrop
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                // 2. Full-Bleed 2D Omni-Directional 78-Card Star Canvas (Pan Up / Down / Left / Right)
                omniDirectional2DCardCanvas(
                    session: session,
                    onTapCard: { deckIdx in
                        handleSanctuaryCardTap(
                            deckIndex: deckIdx,
                            session: session,
                            scrollToSlot: { slotIdx in
                                withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
                                    trayProxy.scrollTo("tray-slot-\(slotIdx)", anchor: .center)
                                }
                            }
                        )
                    }
                )

                // 3. Floating Glass Top HUD (Navigation + 4-Deck Switcher + Active Question & Dynamic Sub-Prompt) & Bottom 问题组 Dock
                VStack(spacing: 0) {
                    sanctuaryFloatingTopHUD(session: session, currentSlotIndex: currentSlotIndex)
                        .padding(.horizontal, TarotSpacing.sm)
                        .padding(.top, 4)

                    Spacer(minLength: 0)

                    floatingQuestionGroupDock(
                        session: session,
                        currentSlotIndex: session.drawnCards.count
                    )
                    .padding(.horizontal, TarotSpacing.sm)
                    .padding(.bottom, 6)
                }
                .frame(maxWidth: 960)

                // 4. Center-Stage 180° 3D Perspective Card-Flip & Fly-Into-问题组 Ceremony Overlay
                if let ceremony = activeFlipCeremony, ceremonyPhase != .idle {
                    centerStage3DFlipOverlay(ceremony: ceremony)
                        .allowsHitTesting(false)
                        .zIndex(20)
                }
            }
            .onAppear {
                triggerDeckUnfurlAnimation()
            }
            .onChange(of: session.deckDealGeneration) { _, _ in
                triggerDeckUnfurlAnimation()
            }
        }
    }

    private var sanctuaryAstrolabeBackdrop: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.49)
            let maxRadius = hypot(size.width, size.height) * 0.46
            let gold = Color(rgba: palette.accentGold)
            let secondary = Color(rgba: palette.accentSecondary)

            let glowRect = CGRect(
                x: center.x - maxRadius * 0.85,
                y: center.y - maxRadius * 0.85,
                width: maxRadius * 1.7,
                height: maxRadius * 1.7
            )
            context.fill(
                Path(ellipseIn: glowRect),
                with: .radialGradient(
                    Gradient(colors: [
                        gold.opacity(0.11),
                        secondary.opacity(0.05),
                        Color.clear,
                    ]),
                    center: center,
                    startRadius: 8,
                    endRadius: maxRadius * 0.85
                )
            )

            let ringFractions: [CGFloat] = [0.24, 0.42, 0.62, 0.84]
            for (idx, frac) in ringFractions.enumerated() {
                let r = maxRadius * frac
                let rect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
                let dash: [CGFloat] = idx.isMultiple(of: 2) ? [] : [5, 7]
                context.stroke(
                    Path(ellipseIn: rect),
                    with: .color(gold.opacity(idx == 1 ? 0.16 : 0.09)),
                    style: StrokeStyle(lineWidth: 0.9, dash: dash)
                )
            }

            for spoke in 0..<12 {
                let angle = Double(spoke) * (.pi / 6.0)
                let innerR = maxRadius * 0.20
                let outerR = maxRadius * 0.84
                var line = Path()
                line.move(
                    to: CGPoint(
                        x: center.x + CGFloat(cos(angle)) * innerR,
                        y: center.y + CGFloat(sin(angle)) * innerR
                    )
                )
                line.addLine(
                    to: CGPoint(
                        x: center.x + CGFloat(cos(angle)) * outerR,
                        y: center.y + CGFloat(sin(angle)) * outerR
                    )
                )
                context.stroke(
                    line,
                    with: .color(gold.opacity(0.055)),
                    style: StrokeStyle(lineWidth: 0.75)
                )
            }
        }
    }

    private func omniDirectional2DCardCanvas(
        session: ActiveRitualSession,
        onTapCard: @escaping (Int) -> Void
    ) -> some View {
        let totalDeckCount = session.shuffledDeck.count

        return ScrollViewReader { canvasProxy in
            ScrollView([.horizontal, .vertical], showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(0..<6, id: \.self) { row in
                        HStack(spacing: 13) {
                            ForEach(0..<13, id: \.self) { col in
                                if let deckIdx = sanctuaryGridDeckIndex(
                                    row: row,
                                    col: col,
                                    totalCount: totalDeckCount
                                ) {
                                    sanctuary2DCardCell(
                                        deckIdx: deckIdx,
                                        row: row,
                                        col: col,
                                        session: session,
                                        onTapCard: onTapCard
                                    )
                                    .id("sanctuary-cell-\(row)-\(col)")
                                }
                            }
                        }
                        .padding(.leading, row.isMultiple(of: 2) ? 0 : 36)
                    }
                }
                .padding(.horizontal, 108)
                .padding(.top, 206)
                .padding(.bottom, 236)
            }
            .defaultScrollAnchor(.center)
            .accessibilityIdentifier("tarot.draw.canvas")
            .onChange(of: session.deckDealGeneration) { _, _ in
                withAnimation(.spring(response: 0.44, dampingFraction: 0.84)) {
                    canvasProxy.scrollTo("sanctuary-cell-2-6", anchor: .center)
                }
            }
        }
    }

    private func sanctuary2DCardCell(
        deckIdx: Int,
        row: Int,
        col: Int,
        session: ActiveRitualSession,
        onTapCard: @escaping (Int) -> Void
    ) -> some View {
        let alreadyChosen = session.selectedDeckIndices.contains(deckIdx)
        let isCurrentlyLifting = (activeFlipCeremony?.deckIndex == deckIdx && ceremonyPhase != .idle)
        let radialDistance = hypot(Double(col) - 6.0, Double(row) - 2.5)
        let staggerDelay = min(0.28, radialDistance * 0.028)
        let subtleTilt = Double(((row * 7 + col * 3) % 5) - 2) * 0.85

        return Button {
            onTapCard(deckIdx)
        } label: {
            ZStack {
                if alreadyChosen {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color(rgba: palette.accentGold).opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(
                                    Color(rgba: palette.accentGold).opacity(0.32),
                                    style: StrokeStyle(lineWidth: 0.9, dash: [4, 4])
                                )
                        )
                        .overlay {
                            Image(systemName: "sparkle")
                                .tarotFont(.micro, weight: .bold)
                                .foregroundStyle(Color(rgba: palette.accentGold).opacity(0.55))
                        }
                        .frame(width: 70, height: 114)
                } else {
                    TarotCardBackView(
                        compact: true,
                        isHighlighted: radialDistance < 1.6
                    )
                    .frame(width: 70, height: 114)
                    .opacity(isCurrentlyLifting ? 0.04 : (isDeckUnfurled ? 1.0 : 0.88))
                    .scaleEffect(isDeckUnfurled ? 1.0 : 0.72)
                    .rotationEffect(.degrees(isDeckUnfurled ? subtleTilt : Double(col - 6) * 4.2))
                    .offset(
                        x: isDeckUnfurled ? 0 : CGFloat(6 - col) * 42,
                        y: isDeckUnfurled ? 0 : CGFloat(2.5 - Double(row)) * 48
                    )
                    .shadow(
                        color: Color.black.opacity(0.34),
                        radius: 7,
                        y: 4
                    )
                    .animation(
                        reduceMotion
                            ? .none
                            : .spring(response: 0.56, dampingFraction: 0.79).delay(staggerDelay),
                        value: isDeckUnfurled
                    )
                }
            }
            .frame(width: 70, height: 114)
            .matchedGeometryEffect(
                id: "canvas-deck-card-\(deckIdx)",
                in: cardFlightNamespace,
                isSource: true
            )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle(pressedScale: 0.93))
        .disabled(alreadyChosen || session.isAwaitingFinalRevealTransition)
        .accessibilityIdentifier("tarot.fan.card.\(deckIdx)")
    }

    private func sanctuaryFloatingTopHUD(
        session: ActiveRitualSession,
        currentSlotIndex: Int
    ) -> some View {
        let activeGeneratedPrompt = session.promptPlan.slotPrompt(at: currentSlotIndex)
        let activeRoleBadge = activeGeneratedPrompt?.badgeLabel.resolve(store.locale)
            ?? resolvedSlotBadgeTitle(session: session, positionIndex: currentSlotIndex)
        let activePromptQuestion = activeGeneratedPrompt?.promptQuestion.resolve(store.locale)
            ?? activeRoleBadge

        return VStack(spacing: 7) {
            // Top Bar: Close + Guided/Classic Step Pill + Inline Reshuffle
            HStack(spacing: 8) {
                Button {
                    isTextFieldFocused = false
                    cancelActiveFlipCeremony()
                    store.dismissRitual()
                } label: {
                    Image(systemName: "xmark")
                        .tarotFont(.control, weight: .bold)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .frame(width: 36, height: 36)
                        .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle())
                .accessibilityIdentifier("tarot.ritual.close")

                Spacer(minLength: 4)

                if session.isGuidedQuestionFlow {
                    guidedStepHeaderPill(session: session)
                } else {
                    classicStepHeaderPill(session: session)
                }

                Spacer(minLength: 4)

                Button {
                    cancelActiveFlipCeremony()
                    store.reshuffleActiveFanDeck()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .tarotFont(.micro, weight: .bold)
                        Text("×\(session.shuffleCount)")
                            .tarotFont(.micro, weight: .bold, monospacedDigits: true)
                    }
                    .foregroundStyle(Color(rgba: palette.accentGold))
                    .padding(.horizontal, 10)
                    .frame(height: 36)
                    .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle())
                .accessibilityLabel("\(TarotStrings.reshuffleButton.resolve(store.locale)) ×\(session.shuffleCount)")
                .accessibilityIdentifier("tarot.ritual.reshuffle")
            }

            // Live 4-Deck Switcher Strip
            inlineDeckEditionSwitcherBar

            // Focal Question + Dynamic Question-Specific Sub-Prompt Banner
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 6) {
                    TarotGlassBadge(
                        text: session.topic.localizedName.resolve(store.locale),
                        systemImage: session.topic.systemImage
                    )

                    TarotStatusPill(
                        "\(min(session.drawnCards.count + 1, session.spread.cardCount))/\(session.spread.cardCount)",
                        tone: .gold,
                        showDot: true
                    )

                    Spacer(minLength: 4)

                    Button {
                        cancelActiveFlipCeremony()
                        store.quickDrawRemainingCards()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "wand.and.stars")
                            Text(TarotStrings.quickIntuitionDrawButton.resolve(store.locale))
                                .lineLimit(1)
                        }
                        .tarotFont(.micro, weight: .bold)
                        .foregroundStyle(Color(rgba: palette.canvasBottom))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule(style: .continuous)
                                .fill(Color(rgba: palette.accentGold))
                        )
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .disabled(session.isAwaitingFinalRevealTransition)
                    .accessibilityIdentifier("tarot.ritual.quickDraw")
                }

                Text("“\(resolvedDisplayQuestion(for: session))”")
                    .tarotFont(.support, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        Image(systemName: "sparkle")
                            .tarotFont(.micro, weight: .bold)
                            .foregroundStyle(Color(rgba: palette.accentGold))
                        Text(
                            activeSlotAttributedPrompt(
                                prefix: "#\(currentSlotIndex + 1) \(activeRoleBadge) ·",
                                role: activePromptQuestion
                            )
                        )
                        .tarotFont(.micro)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    }

                    Text(TarotStrings.sanctuaryOmniPanHint.resolve(store.locale))
                        .tarotFont(.micro)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                        .lineLimit(1)
                        .minimumScaleFactor(0.80)
                }
                .id("active-prompt-\(currentSlotIndex)-\(store.locale.rawValue)")
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .fill(Color(rgba: palette.accentGold).opacity(0.11))
                        .overlay(
                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                .strokeBorder(Color(rgba: palette.accentGold).opacity(0.32), lineWidth: 0.9)
                        )
                )
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
            .animation(.spring(response: 0.34, dampingFraction: 0.82), value: currentSlotIndex)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("tarot.ritual.questionBanner")
        }
    }

    private func centerStage3DFlipOverlay(ceremony: ActiveCardFlipCeremony) -> some View {
        let goldColor = Color(rgba: palette.accentGold)
        let elemColor = Color(rgba: palette.elementTint(for: ceremony.card.element))
        let isAtCenter = (ceremonyPhase == .flippingAtCenter)
        let isShowingFaceDetails = (isAtCenter && ceremonyFlipDegrees >= 90.0)

        return ZStack {
            Color.black
                .opacity(isAtCenter ? 0.44 : 0.0)
                .ignoresSafeArea()

            if isAtCenter {
                Circle()
                    .strokeBorder(
                        LinearGradient(
                            colors: [goldColor.opacity(0.72), elemColor.opacity(0.55), goldColor.opacity(0.20)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
                    .frame(width: 248, height: 248)
                    .background(
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [goldColor.opacity(0.20), elemColor.opacity(0.08), .clear],
                                    center: .center,
                                    startRadius: 12,
                                    endRadius: 132
                                )
                            )
                    )
                    .transition(.scale(scale: 0.82).combined(with: .opacity))
            }

            VStack(spacing: 12) {
                if isAtCenter {
                    TarotStatusPill(
                        "#\(ceremony.targetSlotIndex + 1) \(ceremony.slotBadgeTitle) · \(TarotStrings.centerFlipEnteringGroupBadge.resolve(store.locale))",
                        tone: .gold,
                        showDot: true
                    )
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }

                ceremonyAnimatedCardBody(ceremony: ceremony, goldColor: goldColor)

                if isShowingFaceDetails {
                    VStack(spacing: 4) {
                        HStack(spacing: 6) {
                            Text("\(ceremony.card.roman) · \(ceremony.card.name.resolve(store.locale))")
                                .tarotFont(.cardTitle)
                                .foregroundStyle(Color(rgba: palette.textPrimary))

                            TarotGlassBadge(
                                text: ceremony.drawnCard.orientation.localizedName.resolve(store.locale),
                                tint: ceremony.drawnCard.orientation == .upright ? palette.accentGold : palette.accentSecondary
                            )
                        }

                        Text(ceremony.slotPromptQuestion)
                            .tarotFont(.micro, weight: .medium)
                            .foregroundStyle(Color(rgba: palette.accentGold))
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .tarotGlassSurface(.pill, cornerRadius: TarotRadius.md)
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
                }
            }
        }
    }

    @ViewBuilder
    private func ceremonyAnimatedCardBody(
        ceremony: ActiveCardFlipCeremony,
        goldColor: Color
    ) -> some View {
        let cardFlipContent = TarotTwoSided3DCardFlipView(
            flipDegrees: ceremonyFlipDegrees,
            perspective: 0.48,
            cornerRadius: ceremonyPhase == .flyingIntoGroup ? 10 : TarotRadius.card,
            sheenTint: goldColor
        ) {
            TarotCardBackView(
                compact: ceremonyPhase != .flippingAtCenter,
                isHighlighted: true
            )
        } front: {
            ProceduralTarotCardFaceView(
                card: ceremony.card,
                orientation: ceremony.drawnCard.orientation,
                locale: store.locale,
                compact: ceremonyPhase == .flyingIntoGroup
            )
        }
        .shadow(
            color: goldColor.opacity(ceremonyPhase == .flippingAtCenter ? 0.42 : 0.18),
            radius: ceremonyPhase == .flippingAtCenter ? 22 : 8,
            y: ceremonyPhase == .flippingAtCenter ? 10 : 3
        )

        switch ceremonyPhase {
        case .idle:
            EmptyView()
        case .liftingFromCanvas:
            cardFlipContent
                .matchedGeometryEffect(
                    id: "canvas-deck-card-\(ceremony.deckIndex)",
                    in: cardFlightNamespace,
                    properties: .frame,
                    anchor: .center,
                    isSource: false
                )
        case .flippingAtCenter:
            cardFlipContent
                .frame(width: 158, height: 258)
        case .flyingIntoGroup:
            cardFlipContent
                .matchedGeometryEffect(
                    id: "question-group-slot-\(ceremony.targetSlotIndex)",
                    in: cardFlightNamespace,
                    properties: .frame,
                    anchor: .center,
                    isSource: false
                )
        }
    }

    private var inlineDeckEditionSwitcherBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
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
                        HStack(spacing: 5) {
                            TarotCardBackView(
                                compact: true,
                                isHighlighted: isSelected,
                                edition: edition
                            )
                            .frame(width: 15, height: 24)

                            Text(edition.shortName.resolve(store.locale))
                                .tarotFont(.micro, weight: isSelected ? .bold : .medium)
                                .foregroundStyle(
                                    isSelected
                                        ? Color(rgba: palette.textPrimary)
                                        : Color(rgba: palette.textSecondary)
                                )
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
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
            .padding(.vertical, 5)
        }
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.draw.deckSwitcher")
    }

    private func floatingQuestionGroupDock(
        session: ActiveRitualSession,
        currentSlotIndex: Int
    ) -> some View {
        let spotlightIdx = session.focusedPositionIndex ?? session.lastFlippedPositionIndex
        let spotlightDrawn = spotlightIdx.flatMap { idx in
            session.drawnCards.first(where: { $0.positionIndex == idx })
        }
        let spotlightCard = spotlightDrawn.flatMap { TarotDeckCatalog.card(id: $0.cardId) }

        return VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 6) {
                Image(systemName: "square.stack.3d.up.fill")
                    .tarotFont(.micro, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.accentGold))

                Text(
                    TarotStrings.questionGroupProgressBadge(
                        answered: session.drawnCards.count,
                        total: session.spread.cardCount
                    ).resolve(store.locale)
                )
                .tarotFont(.micro, weight: .bold)
                .foregroundStyle(Color(rgba: palette.textPrimary))

                Spacer()

                if currentSlotIndex < session.spread.cardCount {
                    Text("#\(currentSlotIndex + 1) · \(resolvedSlotBadgeTitle(session: session, positionIndex: currentSlotIndex))")
                        .tarotFont(.micro, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .lineLimit(1)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(0..<session.spread.cardCount, id: \.self) { slotIdx in
                        questionGroupSlotCell(
                            session: session,
                            slotIdx: slotIdx,
                            currentSlotIndex: currentSlotIndex,
                            spotlightIdx: spotlightIdx
                        )
                        .id("tray-slot-\(slotIdx)")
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
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.lg)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.draw.tray")
    }

    @ViewBuilder
    private func questionGroupSlotCell(
        session: ActiveRitualSession,
        slotIdx: Int,
        currentSlotIndex: Int,
        spotlightIdx: Int?
    ) -> some View {
        let shortRole = resolvedSlotBadgeTitle(session: session, positionIndex: slotIdx)
        let drawnForSlot = session.drawnCards.first(where: { $0.positionIndex == slotIdx })
        let isCurrentTarget = (slotIdx == currentSlotIndex)
        let isFocused = (spotlightIdx == slotIdx && drawnForSlot != nil)
        let isMidFlightDestination = (activeFlipCeremony?.targetSlotIndex == slotIdx && ceremonyPhase != .idle)

        if let drawnForSlot, let card = TarotDeckCatalog.card(id: drawnForSlot.cardId) {
            Button {
                store.revealCard(at: slotIdx)
            } label: {
                VStack(spacing: 3) {
                    Text(shortRole)
                        .tarotFont(.micro, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                        .frame(width: 82)

                    ZStack {
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .strokeBorder(
                                Color(rgba: palette.accentGold).opacity(isMidFlightDestination ? 0.75 : 0.25),
                                lineWidth: 1.0
                            )

                        TarotFlippableCardView(
                            card: card,
                            orientation: drawnForSlot.orientation,
                            isRevealed: drawnForSlot.isRevealed,
                            locale: store.locale,
                            compact: true,
                            isFreshlyFlipped: session.lastFlippedPositionIndex == slotIdx && !isMidFlightDestination
                        )
                        .opacity(isMidFlightDestination ? 0.0 : 1.0)
                    }
                    .frame(width: 52, height: 84)
                    .matchedGeometryEffect(
                        id: "question-group-slot-\(slotIdx)",
                        in: cardFlightNamespace,
                        isSource: true
                    )

                    Text(card.name.resolve(store.locale))
                        .tarotFont(.micro, weight: .bold, design: .serif)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .frame(width: 72)
                        .opacity(isMidFlightDestination ? 0.35 : 1.0)

                    Text(drawnForSlot.orientation.localizedName.resolve(store.locale))
                        .tarotFont(.micro, weight: .medium)
                        .foregroundStyle(
                            drawnForSlot.orientation == .reversed
                                ? Color(rgba: palette.accentSecondary)
                                : Color(rgba: palette.accentGold)
                        )
                        .lineLimit(1)
                        .opacity(isMidFlightDestination ? 0.35 : 1.0)
                }
                .padding(.horizontal, 5)
                .padding(.vertical, 5)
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
                                    lineWidth: isFocused ? 1.25 : 0.85
                                )
                        )
                )
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityIdentifier("tarot.draw.tray.slot.\(slotIdx)")
        } else {
            VStack(spacing: 3) {
                Text(shortRole)
                    .tarotFont(.micro, weight: isCurrentTarget ? .bold : .medium)
                    .foregroundStyle(
                        isCurrentTarget
                            ? Color(rgba: palette.accentGold)
                            : Color(rgba: palette.textMuted)
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .frame(width: 82)

                ZStack {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(
                            isCurrentTarget
                                ? Color(rgba: palette.accentGold).opacity(0.09)
                                : Color.white.opacity(0.025)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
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

                    VStack(spacing: 3) {
                        Image(systemName: isCurrentTarget ? "hand.tap.fill" : "sparkles")
                            .tarotFont(.support, weight: .semibold)
                            .foregroundStyle(
                                isCurrentTarget
                                    ? Color(rgba: palette.accentGold)
                                    : Color(rgba: palette.textMuted).opacity(0.65)
                            )
                        Text("\(slotIdx + 1)")
                            .tarotFont(.micro, weight: .bold, monospacedDigits: true)
                            .foregroundStyle(
                                isCurrentTarget
                                    ? Color(rgba: palette.textPrimary)
                                    : Color(rgba: palette.textMuted)
                            )
                    }
                }
                .frame(width: 52, height: 84)
                .matchedGeometryEffect(
                    id: "question-group-slot-\(slotIdx)",
                    in: cardFlightNamespace,
                    isSource: true
                )

                Text(TarotStrings.slotPendingPlaceholder.resolve(store.locale))
                    .tarotFont(.micro)
                    .foregroundStyle(Color(rgba: palette.textMuted))
                    .lineLimit(1)
            }
            .padding(.horizontal, 5)
            .padding(.vertical, 5)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("tarot.draw.tray.slot.\(slotIdx)")
        }
    }

    private func justFlippedSpotlightBanner(
        session: ActiveRitualSession,
        spotlightDrawn: DrawnCard,
        spotlightCard: TarotCard
    ) -> some View {
        let posTitle = resolvedSlotBadgeTitle(
            session: session,
            positionIndex: spotlightDrawn.positionIndex
        )
        let plainOneLiner = spotlightCard.meaning(for: spotlightDrawn.orientation).advice.resolve(store.locale)

        return HStack(alignment: .center, spacing: 8) {
            TarotStatusPill(
                TarotStrings.justFlippedBadge.resolve(store.locale),
                tone: .positive,
                showDot: true
            )

            Text("\(posTitle) · \(spotlightCard.name.resolve(store.locale))（\(spotlightDrawn.orientation.localizedName.resolve(store.locale))）：\(plainOneLiner)")
                .tarotFont(.micro, weight: .medium)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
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
                            let plainRole = resolvedSlotBadgeTitle(session: session, positionIndex: drawn.positionIndex)
                            let isFocused = (focusedIdx == drawn.positionIndex)

                            Button {
                                store.revealCard(at: drawn.positionIndex)
                            } label: {
                                VStack(spacing: 5) {
                                    Text(plainRole)
                                        .tarotFont(.micro, weight: .bold)
                                        .foregroundStyle(Color(rgba: palette.accentGold))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.70)
                                        .frame(width: session.spread.cardCount == 1 ? 124 : 92)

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
                    let plainRole = resolvedSlotBadgeTitle(
                        session: session,
                        positionIndex: drawn.positionIndex
                    )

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

                Spacer(minLength: 6)

                HStack(spacing: 6) {
                    TarotSignalMeter(
                        filledBars: bars,
                        totalBars: 3,
                        tint: answer.tone == .favorable ? palette.statusPositive : palette.accentGold
                    )

                    Text("\(answer.confidencePercent)%")
                        .tarotFont(.support, weight: .bold, monospacedDigits: true)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .lineLimit(1)
                }
                .fixedSize(horizontal: true, vertical: false)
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

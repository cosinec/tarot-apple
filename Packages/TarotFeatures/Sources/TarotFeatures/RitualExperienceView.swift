import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Full-screen interactive Tarot reading experience supporting both the 2-step Guided Question Flow and the 4-stage Classic Ritual.
public struct RitualExperienceView: View {
    private static let sanctuaryCoordSpace = "sanctuaryAltarSpace"

    @MainActor
    private final class SanctuaryFrameRegistry {
        var cardFrames: [Int: CGRect] = [:]
        var cardTilts: [Int: Double] = [:]
        var slotFrames: [Int: CGRect] = [:]
        var containerSize: CGSize = CGSize(width: 393, height: 760)
    }

    private enum CeremonyFlightPhase: Equatable {
        case idle
        case liftingAndFlipping
        case flyingIntoPedestal
    }

    private struct ActiveCardFlipCeremony: Equatable {
        let ceremonyId: UUID
        let deckIndex: Int
        let targetSlotIndex: Int
        let drawnCard: DrawnCard
        let card: TarotCard
        let slotBadgeTitle: String
        let startRect: CGRect
        let centerRect: CGRect
        var targetRect: CGRect
        let initialTiltDegrees: Double
        let landingTiltDegrees: Double
    }

    private struct CardTrajectoryFlightModifier: ViewModifier, Animatable {
        var liftProgress: CGFloat
        var depositProgress: CGFloat
        let baseSize: CGSize
        let startRect: CGRect
        let centerRect: CGRect
        let targetRect: CGRect
        let initialTiltDegrees: Double
        let landingTiltDegrees: Double

        nonisolated var animatableData: AnimatablePair<CGFloat, CGFloat> {
            get { AnimatablePair(liftProgress, depositProgress) }
            set {
                liftProgress = newValue.first
                depositProgress = newValue.second
            }
        }

        func body(content: Content) -> some View {
            let lp = min(1.0, max(0.0, liftProgress))
            let dp = min(1.0, max(0.0, depositProgress))

            // Phase 1: Lift smoothly from tapped 2D canvas card to Center Stage
            let liftedMidX = startRect.midX + (centerRect.midX - startRect.midX) * lp
            let liftedMidY = startRect.midY + (centerRect.midY - startRect.midY) * lp - sin(lp * .pi) * 14.0
            let liftedW = startRect.width + (centerRect.width - startRect.width) * lp
            let liftedH = startRect.height + (centerRect.height - startRect.height) * lp
            let liftedTilt = initialTiltDegrees * Double(1.0 - lp)

            // Phase 2: Parabolic arc & scale-down flight directly into the target Altar Pedestal
            let dx = targetRect.midX - liftedMidX
            let sideArc = max(-24.0, min(24.0, dx * 0.16)) * sin(dp * .pi)
            let crestLift = -sin(dp * .pi) * 28.0
            let currentX = liftedMidX + dx * dp + sideArc
            let currentY = liftedMidY + (targetRect.midY - liftedMidY) * dp + crestLift
            let currentW = liftedW + (targetRect.width - liftedW) * dp
            let currentH = liftedH + (targetRect.height - liftedH) * dp

            let bankDegrees = Double(max(-9.0, min(9.0, dx * 0.048))) * Double(sin(dp * .pi))
            let currentTilt = liftedTilt * Double(1.0 - dp) + landingTiltDegrees * Double(dp) + bankDegrees

            let scaleX = max(0.12, currentW / max(1.0, baseSize.width))
            let scaleY = max(0.12, currentH / max(1.0, baseSize.height))

            content
                .frame(width: baseSize.width, height: baseSize.height)
                .scaleEffect(x: scaleX, y: scaleY)
                .rotationEffect(.degrees(currentTilt))
                .position(x: currentX, y: currentY)
        }
    }

    @Bindable var store: TarotAppStore
    @State private var frameRegistry = SanctuaryFrameRegistry()
    @State private var journalDraftNote: String = ""
    @State private var selectedMood: MoodTag?
    @State private var showAdvancedMechanics: Bool = false
    @State private var isDeckUnfurled: Bool = true
    @State private var activeFlipCeremony: ActiveCardFlipCeremony?
    @State private var ceremonyPhase: CeremonyFlightPhase = .idle
    @State private var ceremonyFlipDegrees: Double = 0
    @State private var ceremonyLiftProgress: CGFloat = 0
    @State private var ceremonyDepositProgress: CGFloat = 0
    @State private var justLandedSlotIndex: Int?
    @State private var isFinaleConvergenceActive: Bool = false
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
                ZStack {
                    if session.stage == .fanDraw {
                        dedicatedCardDrawSanctuary(session: session)
                            .transition(
                                .asymmetric(
                                    insertion: .opacity,
                                    removal: .opacity.combined(with: .scale(scale: 1.03))
                                )
                            )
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
                        .transition(
                            .asymmetric(
                                insertion: .opacity.combined(with: .scale(scale: 0.97)),
                                removal: .opacity
                            )
                        )
                    }
                }
                .animation(
                    reduceMotion ? nil : .spring(response: 0.48, dampingFraction: 0.86),
                    value: session.stage
                )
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
        ceremonyLiftProgress = 0
        ceremonyDepositProgress = 0
        justLandedSlotIndex = nil
        isFinaleConvergenceActive = false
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
    private static let romanOrdinals: [String] = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]

    private func romanNumeral(for oneBasedIndex: Int) -> String {
        let idx = oneBasedIndex - 1
        if Self.romanOrdinals.indices.contains(idx) {
            return Self.romanOrdinals[idx]
        }
        return "\(oneBasedIndex)"
    }

    /// Strips redundant role prefix (e.g. `"果断出手推进：走这条路接下来会怎样？"` -> `"走这条路接下来会怎样？"`)
    /// because the role title is already inscribed in the golden Roman crest directly above.
    private func conciseAltarSubPrompt(roleBadge: String, rawPrompt: String) -> String {
        let trimmedBadge = roleBadge.trimmingCharacters(in: .whitespacesAndNewlines)
        var cleaned = rawPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedBadge.isEmpty else { return cleaned }

        let separators = ["：", ": ", ":", " — ", " - ", " · "]
        for sep in separators {
            let prefix = trimmedBadge + sep
            if cleaned.hasPrefix(prefix) {
                cleaned = String(cleaned.dropFirst(prefix.count)).trimmingCharacters(in: .whitespacesAndNewlines)
                break
            }
        }
        return cleaned.isEmpty ? rawPrompt : cleaned
    }

    /// Formats compound role badges (`"果断出手推进 · 走向"`) onto two balanced centered lines
    /// so 5-slot Altar pedestals never truncate with `"..."` ellipses.
    private func formattedPedestalRoleLabel(_ rawRole: String) -> String {
        let trimmed = rawRole.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.contains(" · ") {
            return trimmed.replacingOccurrences(of: " · ", with: "\n")
        }
        return trimmed
    }

    private func pedestalCardDimensions(for totalSlots: Int) -> CGSize {
        switch totalSlots {
        case 1:
            return CGSize(width: 64, height: 104)
        case 2...3:
            return CGSize(width: 58, height: 94)
        default:
            return CGSize(width: 52, height: 85)
        }
    }

    private func pedestalArcAngleDegrees(slotIndex: Int, totalSlots: Int) -> Double {
        guard totalSlots > 1, totalSlots <= 5 else { return 0 }
        let center = Double(totalSlots - 1) * 0.5
        return (Double(slotIndex) - center) * 1.85
    }

    private func pedestalArcVerticalOffset(slotIndex: Int, totalSlots: Int) -> CGFloat {
        guard totalSlots > 1, totalSlots <= 5 else { return 0 }
        let center = Double(totalSlots - 1) * 0.5
        let dist = abs(Double(slotIndex) - center)
        return CGFloat(dist * dist * 1.45)
    }

    private func resolvedStartCardRect(deckIndex: Int, in containerSize: CGSize) -> CGRect {
        if let measured = frameRegistry.cardFrames[deckIndex],
           measured.width > 12,
           measured.height > 12
        {
            return measured
        }
        return CGRect(
            x: containerSize.width * 0.5 - 34,
            y: containerSize.height * 0.36 - 55,
            width: 68,
            height: 110
        )
    }

    private func resolvedTargetPedestalRect(
        slotIndex: Int,
        totalSlots: Int,
        in containerSize: CGSize
    ) -> CGRect {
        if let measured = frameRegistry.slotFrames[slotIndex],
           measured.width > 12,
           measured.height > 12
        {
            return measured
        }
        let size = pedestalCardDimensions(for: totalSlots)
        let clampedTotal = max(1, min(totalSlots, 5))
        let clampedSlot = min(max(0, slotIndex), clampedTotal - 1)
        let spacing: CGFloat = clampedTotal <= 3 ? 18 : 10
        let totalRowWidth = CGFloat(clampedTotal) * size.width + CGFloat(max(0, clampedTotal - 1)) * spacing
        let startX = (containerSize.width - totalRowWidth) * 0.5
        let x = startX + CGFloat(clampedSlot) * (size.width + spacing)
        let y = containerSize.height - size.height - 54 + pedestalArcVerticalOffset(slotIndex: clampedSlot, totalSlots: clampedTotal)
        return CGRect(x: x, y: y, width: size.width, height: size.height)
    }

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
        scrollToSlot: @escaping (Int) -> Void
    ) {
        guard let liveSession = store.activeRitual,
              liveSession.stage == .fanDraw,
              !liveSession.isAwaitingFinalRevealTransition
        else { return }

        let totalSlots = liveSession.spread.cardCount
        let targetSlotIndex = liveSession.drawnCards.count
        guard targetSlotIndex < totalSlots else { return }

        let generatedPrompt = liveSession.promptPlan.slotPrompt(at: targetSlotIndex)
        let badgeTitle = generatedPrompt?.badgeLabel.resolve(store.locale)
            ?? resolvedSlotBadgeTitle(session: liveSession, positionIndex: targetSlotIndex)

        let containerSize = frameRegistry.containerSize
        let startRect = resolvedStartCardRect(deckIndex: deckIndex, in: containerSize)
        let initialTilt = frameRegistry.cardTilts[deckIndex] ?? 0
        let centerCardSize = CGSize(width: 156, height: 254)
        let centerStageY = min(max(containerSize.height * 0.37, 190), containerSize.height * 0.45)
        let centerRect = CGRect(
            x: containerSize.width * 0.5 - centerCardSize.width * 0.5,
            y: centerStageY - centerCardSize.height * 0.5,
            width: centerCardSize.width,
            height: centerCardSize.height
        )
        let initialTargetRect = resolvedTargetPedestalRect(
            slotIndex: targetSlotIndex,
            totalSlots: totalSlots,
            in: containerSize
        )
        let landingTilt = pedestalArcAngleDegrees(slotIndex: targetSlotIndex, totalSlots: totalSlots)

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
            justLandedSlotIndex = targetSlotIndex
            if store.activeRitual?.isAwaitingFinalRevealTransition == true {
                store.finishDeferredFanDrawIfReady()
            }
            return
        }

        flipCeremonyTask?.cancel()
        let ceremonyId = UUID()
        ceremonyFlipDegrees = 0
        ceremonyLiftProgress = 0
        ceremonyDepositProgress = 0
        ceremonyPhase = .liftingAndFlipping
        activeFlipCeremony = ActiveCardFlipCeremony(
            ceremonyId: ceremonyId,
            deckIndex: deckIndex,
            targetSlotIndex: targetSlotIndex,
            drawnCard: drawn,
            card: card,
            slotBadgeTitle: badgeTitle,
            startRect: startRect,
            centerRect: centerRect,
            targetRect: initialTargetRect,
            initialTiltDegrees: initialTilt,
            landingTiltDegrees: landingTilt
        )

        flipCeremonyTask = Task { @MainActor in
            await Task.yield()
            guard !Task.isCancelled, activeFlipCeremony?.ceremonyId == ceremonyId else { return }

            // Stage 1: Lift smoothly from tapped card to Center Stage while executing 180° two-sided 3D flip
            withAnimation(.spring(response: 0.35, dampingFraction: 0.83)) {
                ceremonyLiftProgress = 1.0
            }
            withAnimation(.spring(response: 0.52, dampingFraction: 0.79)) {
                ceremonyFlipDegrees = 180.0
            }

            try? await Task.sleep(for: .milliseconds(510))
            guard !Task.isCancelled, activeFlipCeremony?.ceremonyId == ceremonyId else { return }

            // Refresh live destination pedestal CGRect right before launching parabolic arc flight into Question Altar
            activeFlipCeremony?.targetRect = resolvedTargetPedestalRect(
                slotIndex: targetSlotIndex,
                totalSlots: totalSlots,
                in: frameRegistry.containerSize
            )

            // Stage 2: Parabolic arc & scale-down flight directly into the target Altar Pedestal
            withAnimation(.spring(response: 0.42, dampingFraction: 0.80)) {
                ceremonyPhase = .flyingIntoPedestal
                ceremonyDepositProgress = 1.0
            }

            try? await Task.sleep(for: .milliseconds(385))
            guard !Task.isCancelled, activeFlipCeremony?.ceremonyId == ceremonyId else { return }

            // Stage 3: Dock into Altar Pedestal with golden ripple & crisp haptic
            store.triggerCardLandInGroupHaptic()
            withAnimation(.spring(response: 0.32, dampingFraction: 0.72)) {
                justLandedSlotIndex = targetSlotIndex
                activeFlipCeremony = nil
                ceremonyPhase = .idle
                ceremonyFlipDegrees = 0
                ceremonyLiftProgress = 0
                ceremonyDepositProgress = 0
            }

            // Stage 4: If all cards are now seated in the Altar, play synchronized golden convergence & enter Revelation
            if store.activeRitual?.isAwaitingFinalRevealTransition == true {
                withAnimation(.spring(response: 0.36, dampingFraction: 0.78)) {
                    isFinaleConvergenceActive = true
                }
                try? await Task.sleep(for: .milliseconds(320))
                guard !Task.isCancelled else { return }
                isFinaleConvergenceActive = false
                store.finishDeferredFanDrawIfReady()
            } else {
                let landedSlot = targetSlotIndex
                try? await Task.sleep(for: .milliseconds(420))
                if !Task.isCancelled, justLandedSlotIndex == landedSlot {
                    withAnimation(.easeOut(duration: 0.25)) {
                        justLandedSlotIndex = nil
                    }
                }
            }
        }
    }

    private func dedicatedCardDrawSanctuary(session: ActiveRitualSession) -> some View {
        let currentSlotIndex = min(session.drawnCards.count, max(0, session.spread.cardCount - 1))

        return GeometryReader { geo in
            ScrollViewReader { trayProxy in
                ZStack {
                    // 1. Ambient Sacred Astrolabe & Starlight Canvas Backdrop
                    sanctuaryAstrolabeBackdrop
                        .ignoresSafeArea()
                        .allowsHitTesting(false)

                    // 2. Non-Overlapping 3-Zone Sanctuary Architecture:
                    //    [Top Bar (44pt, zero text clutter)] -> [Unobstructed 2D 78-Card Constellation] -> [Lower Ceremonial Question Altar]
                    VStack(spacing: 0) {
                        sanctuaryMinimalTopBar(session: session)
                            .padding(.horizontal, TarotSpacing.md)
                            .padding(.top, 4)
                            .padding(.bottom, 4)
                            .frame(maxWidth: 960)

                        omniDirectional2DCardCanvas(
                            session: session,
                            onTapCard: { deckIdx in
                                handleSanctuaryCardTap(
                                    deckIndex: deckIdx,
                                    scrollToSlot: { slotIdx in
                                        if session.spread.cardCount > 5 {
                                            withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                                                trayProxy.scrollTo("tray-slot-\(slotIdx)", anchor: .center)
                                            }
                                        }
                                    }
                                )
                            }
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .mask(
                            VStack(spacing: 0) {
                                LinearGradient(
                                    colors: [.clear, .black],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .frame(height: 14)

                                Rectangle().fill(.black)

                                LinearGradient(
                                    colors: [.black, .clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .frame(height: 16)
                            }
                        )

                        sanctuaryLowerQuestionAltar(
                            session: session,
                            currentSlotIndex: currentSlotIndex
                        )
                        .frame(maxWidth: 820)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    // 3. Single-Identity Continuous Trajectory 3D Card-Flip & Parabolic Flight Into Altar Pedestal
                    if let ceremony = activeFlipCeremony, ceremonyPhase != .idle {
                        centerStage3DFlipOverlay(ceremony: ceremony)
                            .allowsHitTesting(false)
                            .zIndex(30)
                    }
                }
                .coordinateSpace(name: Self.sanctuaryCoordSpace)
                .onAppear {
                    frameRegistry.containerSize = geo.size
                    isFinaleConvergenceActive = false
                    triggerDeckUnfurlAnimation()
                }
                .onChange(of: geo.size) { _, newSize in
                    frameRegistry.containerSize = newSize
                }
                .onChange(of: session.deckDealGeneration) { _, _ in
                    isFinaleConvergenceActive = false
                    justLandedSlotIndex = nil
                    triggerDeckUnfurlAnimation()
                }
            }
        }
    }

    private var sanctuaryAstrolabeBackdrop: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.39)
            let maxRadius = hypot(size.width, size.height) * 0.44
            let gold = Color(rgba: palette.accentGold)
            let secondary = Color(rgba: palette.accentSecondary)

            let glowRect = CGRect(
                x: center.x - maxRadius * 0.82,
                y: center.y - maxRadius * 0.82,
                width: maxRadius * 1.64,
                height: maxRadius * 1.64
            )
            context.fill(
                Path(ellipseIn: glowRect),
                with: .radialGradient(
                    Gradient(colors: [
                        gold.opacity(0.09),
                        secondary.opacity(0.045),
                        Color.clear,
                    ]),
                    center: center,
                    startRadius: 8,
                    endRadius: maxRadius * 0.82
                )
            )

            let ringFractions: [CGFloat] = [0.24, 0.42, 0.62, 0.84]
            for (idx, frac) in ringFractions.enumerated() {
                let r = maxRadius * frac
                let rect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
                let dash: [CGFloat] = idx.isMultiple(of: 2) ? [] : [5, 7]
                context.stroke(
                    Path(ellipseIn: rect),
                    with: .color(gold.opacity(idx == 1 ? 0.14 : 0.08)),
                    style: StrokeStyle(lineWidth: 0.85, dash: dash)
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
                    with: .color(gold.opacity(0.05)),
                    style: StrokeStyle(lineWidth: 0.7)
                )
            }
        }
    }

    // MARK: - Zone 1: Ultra-Minimal Astral Top Bar (Zero Text Paragraphs, Zero Card Occlusion)

    private func sanctuaryMinimalTopBar(session: ActiveRitualSession) -> some View {
        HStack(spacing: 8) {
            Button {
                isTextFieldFocused = false
                cancelActiveFlipCeremony()
                store.dismissRitual()
            } label: {
                Image(systemName: "xmark")
                    .tarotFont(.support, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .frame(width: 34, height: 34)
                    .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityIdentifier("tarot.ritual.close")

            Spacer(minLength: 4)

            jewelDeckEmblemSwitcher

            Spacer(minLength: 4)

            HStack(spacing: 6) {
                Button {
                    cancelActiveFlipCeremony()
                    store.reshuffleActiveFanDeck()
                } label: {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .tarotFont(.support, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .frame(width: 34, height: 34)
                        .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle())
                .disabled(session.isAwaitingFinalRevealTransition)
                .accessibilityLabel(TarotStrings.reshuffleButton.resolve(store.locale))
                .accessibilityIdentifier("tarot.ritual.reshuffle")

                Button {
                    cancelActiveFlipCeremony()
                    store.quickDrawRemainingCards()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "wand.and.stars")
                        Text(TarotStrings.quickDrawCompactButton.resolve(store.locale))
                            .lineLimit(1)
                    }
                    .tarotFont(.micro, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.accentGold))
                    .padding(.horizontal, 10)
                    .frame(height: 34)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color(rgba: palette.accentGold).opacity(0.14))
                            .overlay(
                                Capsule(style: .continuous)
                                    .strokeBorder(Color(rgba: palette.accentGold).opacity(0.55), lineWidth: 1.0)
                            )
                    )
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle())
                .disabled(session.isAwaitingFinalRevealTransition)
                .accessibilityLabel(TarotStrings.quickIntuitionDrawButton.resolve(store.locale))
                .accessibilityIdentifier("tarot.ritual.quickDraw")
            }
        }
    }

    /// Jewel-like 4-Deck miniature card-back switcher capsule with zero verbose text labels.
    private var jewelDeckEmblemSwitcher: some View {
        HStack(spacing: 6) {
            ForEach(TarotDeckEdition.allCases) { edition in
                let isSelected = (store.preferences.deckEdition == edition)
                Button {
                    store.setDeckEdition(edition)
                } label: {
                    VStack(spacing: 2) {
                        TarotCardBackView(
                            compact: true,
                            isHighlighted: isSelected,
                            edition: edition
                        )
                        .frame(width: 19, height: 30)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .strokeBorder(
                                    isSelected
                                        ? Color(rgba: palette.accentGold)
                                        : Color.white.opacity(0.14),
                                    lineWidth: isSelected ? 1.3 : 0.6
                                )
                        )
                        .scaleEffect(isSelected ? 1.06 : 0.94)
                        .opacity(isSelected ? 1.0 : 0.68)

                        Circle()
                            .fill(isSelected ? Color(rgba: palette.accentGold) : Color.clear)
                            .frame(width: 3.5, height: 3.5)
                    }
                    .padding(.horizontal, 3)
                    .padding(.top, 4)
                    .padding(.bottom, 2)
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle())
                .accessibilityLabel(edition.localizedName.resolve(store.locale))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier("tarot.draw.deck.\(edition.rawValue)")
            }
        }
        .padding(.horizontal, 8)
        .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.draw.deckSwitcher")
    }

    // MARK: - Zone 2: Unobstructed 2D 78-Card Star Constellation (Uniform Card Backs, Zero Glow Anomaly)

    private func omniDirectional2DCardCanvas(
        session: ActiveRitualSession,
        onTapCard: @escaping (Int) -> Void
    ) -> some View {
        let totalDeckCount = session.shuffledDeck.count
        let coordSpaceName = Self.sanctuaryCoordSpace

        return ScrollViewReader { canvasProxy in
            ScrollView([.horizontal, .vertical], showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(0..<6, id: \.self) { row in
                        HStack(spacing: 12) {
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
                                        coordSpaceName: coordSpaceName,
                                        session: session,
                                        onTapCard: onTapCard
                                    )
                                    .id("sanctuary-cell-\(row)-\(col)")
                                }
                            }
                        }
                        .padding(.leading, row.isMultiple(of: 2) ? 0 : 34)
                    }
                }
                .padding(.horizontal, 68)
                .padding(.vertical, 22)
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
        coordSpaceName: String,
        session: ActiveRitualSession,
        onTapCard: @escaping (Int) -> Void
    ) -> some View {
        let alreadyChosen = session.selectedDeckIndices.contains(deckIdx)
        let isCurrentlyLifting = (activeFlipCeremony?.deckIndex == deckIdx && ceremonyPhase != .idle)
        let radialDistance = hypot(Double(col) - 6.0, Double(row) - 2.5)
        let staggerDelay = min(0.26, radialDistance * 0.025)
        let subtleTilt = Double(((row * 7 + col * 3) % 5) - 2) * 0.75

        return Button {
            onTapCard(deckIdx)
        } label: {
            ZStack {
                if alreadyChosen {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(Color(rgba: palette.accentGold).opacity(0.035))
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .strokeBorder(
                                    Color(rgba: palette.accentGold).opacity(0.24),
                                    style: StrokeStyle(lineWidth: 0.8, dash: [3, 4])
                                )
                        )
                        .overlay {
                            Image(systemName: "sparkle")
                                .tarotFont(.micro, weight: .semibold)
                                .foregroundStyle(Color(rgba: palette.accentGold).opacity(0.42))
                        }
                        .frame(width: 68, height: 110)
                        .opacity(isCurrentlyLifting ? 0.0 : 1.0)
                } else {
                    // Strictly uniform `isHighlighted: false` across all 78 cards — no artificial central glow
                    TarotCardBackView(
                        compact: true,
                        isHighlighted: false
                    )
                    .frame(width: 68, height: 110)
                    .opacity(isCurrentlyLifting ? 0.0 : (isDeckUnfurled ? 1.0 : 0.86))
                    .scaleEffect(isDeckUnfurled ? 1.0 : 0.72)
                    .rotationEffect(.degrees(isDeckUnfurled ? subtleTilt : Double(col - 6) * 4.0))
                    .offset(
                        x: isDeckUnfurled ? 0 : CGFloat(6 - col) * 40,
                        y: isDeckUnfurled ? 0 : CGFloat(2.5 - Double(row)) * 44
                    )
                    .shadow(
                        color: Color.black.opacity(0.32),
                        radius: 6,
                        y: 3
                    )
                    .animation(
                        reduceMotion
                            ? .none
                            : .spring(response: 0.54, dampingFraction: 0.80).delay(staggerDelay),
                        value: isDeckUnfurled
                    )
                }
            }
            .frame(width: 68, height: 110)
            .onGeometryChange(
                for: CGRect.self,
                of: { proxy in proxy.frame(in: .named(coordSpaceName)) },
                action: { newRect in
                    frameRegistry.cardFrames[deckIdx] = newRect
                    frameRegistry.cardTilts[deckIdx] = subtleTilt
                }
            )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle(pressedScale: 0.94))
        .disabled(alreadyChosen || session.isAwaitingFinalRevealTransition)
        .accessibilityIdentifier("tarot.fan.card.\(deckIdx)")
    }

    // MARK: - Zone 3: Immersive Sacred Question Altar Below the Card Deck (Low-Text Ceremonial Pedestals)

    private func sanctuaryLowerQuestionAltar(
        session: ActiveRitualSession,
        currentSlotIndex: Int
    ) -> some View {
        let totalSlots = session.spread.cardCount
        let allCardsDrawn = (session.drawnCards.count >= totalSlots)
        let activeGeneratedPrompt = session.promptPlan.slotPrompt(at: currentSlotIndex)
        let activeRoleBadge = activeGeneratedPrompt?.badgeLabel.resolve(store.locale)
            ?? resolvedSlotBadgeTitle(session: session, positionIndex: currentSlotIndex)
        let rawPromptQuestion = activeGeneratedPrompt?.promptQuestion.resolve(store.locale)
            ?? activeRoleBadge
        let conciseSubPrompt = conciseAltarSubPrompt(
            roleBadge: activeRoleBadge,
            rawPrompt: rawPromptQuestion
        )
        let spotlightIdx = session.focusedPositionIndex ?? session.lastFlippedPositionIndex
        let spotlightDrawn = spotlightIdx.flatMap { idx in
            session.drawnCards.first(where: { $0.positionIndex == idx })
        }
        let spotlightCard = spotlightDrawn.flatMap { TarotDeckCatalog.card(id: $0.cardId) }

        return VStack(spacing: 8) {
            // 1. Curved Golden Astrolabe Horizon Divider with Star Constellation Pips
            altarCelestialHorizonArc(
                drawnCount: session.drawnCards.count,
                totalCount: totalSlots
            )
            .frame(height: 16)

            // 2. Centered Poetic Question & Active Pedestal Inscription (Ultra-Low Text, Zero Redundancy)
            VStack(spacing: 4) {
                if allCardsDrawn {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .tarotFont(.micro, weight: .bold)
                        Text(TarotStrings.altarAllCardsGatheredCrest.resolve(store.locale))
                            .tarotFont(.support, weight: .bold, design: .serif)
                        Image(systemName: "sparkles")
                            .tarotFont(.micro, weight: .bold)
                    }
                    .foregroundStyle(Color(rgba: palette.accentGold))
                    .frame(minHeight: 40)
                } else {
                    HStack(spacing: 6) {
                        Text("✦")
                            .tarotFont(.micro, weight: .bold)
                        Text("\(romanNumeral(for: currentSlotIndex + 1)) / \(romanNumeral(for: totalSlots)) · \(activeRoleBadge)")
                            .tarotFont(.micro, weight: .bold, design: .serif)
                            .tracking(0.8)
                        Text("✦")
                            .tarotFont(.micro, weight: .bold)
                    }
                    .foregroundStyle(Color(rgba: palette.accentGold))

                    Text(totalSlots == 1 ? resolvedDisplayQuestion(for: session) : conciseSubPrompt)
                        .tarotFont(.support, weight: .medium, design: .serif)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.86)
                        .frame(minHeight: 22)
                }
            }
            .padding(.horizontal, TarotSpacing.md)
            .frame(maxWidth: .infinity)
            .id("altar-prompt-\(allCardsDrawn ? 99 : currentSlotIndex)-\(store.locale.rawValue)")
            .animation(.spring(response: 0.34, dampingFraction: 0.84), value: currentSlotIndex)
            .animation(.spring(response: 0.34, dampingFraction: 0.84), value: allCardsDrawn)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("tarot.ritual.questionBanner")

            // 3. Symmetric Celestial Pedestal Arc (All 1/3/5 Pedestals Visible Simultaneously on Screen)
            Group {
                if totalSlots <= 5 {
                    HStack(alignment: .top, spacing: totalSlots <= 3 ? 18 : 10) {
                        ForEach(0..<totalSlots, id: \.self) { slotIdx in
                            altarPedestalSlot(
                                session: session,
                                slotIdx: slotIdx,
                                totalSlots: totalSlots,
                                currentSlotIndex: session.drawnCards.count,
                                spotlightIdx: spotlightIdx
                            )
                            .offset(y: pedestalArcVerticalOffset(slotIndex: slotIdx, totalSlots: totalSlots))
                            .id("tray-slot-\(slotIdx)")
                        }
                    }
                    .padding(.top, 2)
                    .padding(.bottom, totalSlots == 5 ? 6 : 2)
                    .frame(maxWidth: .infinity)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(alignment: .top, spacing: 10) {
                            ForEach(0..<totalSlots, id: \.self) { slotIdx in
                                altarPedestalSlot(
                                    session: session,
                                    slotIdx: slotIdx,
                                    totalSlots: totalSlots,
                                    currentSlotIndex: session.drawnCards.count,
                                    spotlightIdx: spotlightIdx
                                )
                                .id("tray-slot-\(slotIdx)")
                            }
                        }
                        .padding(.horizontal, TarotSpacing.md)
                        .padding(.vertical, 2)
                    }
                }
            }

            // 4. Constant-Height Single-Line Starlight Whisper Footer (Zero Vertical Layout Jump)
            altarFooterWhisperBar(
                session: session,
                allCardsDrawn: allCardsDrawn,
                spotlightDrawn: spotlightDrawn,
                spotlightCard: spotlightCard
            )
            .frame(height: 28)
            .padding(.horizontal, TarotSpacing.md)
        }
        .padding(.top, 2)
        .padding(.bottom, 8)
        .background(
            ZStack(alignment: .top) {
                LinearGradient(
                    colors: [
                        Color(rgba: palette.canvasBottom).opacity(0.0),
                        Color(rgba: palette.canvasBottom).opacity(0.84),
                        Color(rgba: palette.canvasBottom).opacity(0.96),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                RadialGradient(
                    colors: [
                        Color(rgba: palette.accentGold).opacity(isFinaleConvergenceActive ? 0.24 : 0.10),
                        Color.clear,
                    ],
                    center: .top,
                    startRadius: 8,
                    endRadius: 240
                )
            }
            .ignoresSafeArea(edges: .bottom)
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.draw.tray")
    }

    private func altarCelestialHorizonArc(drawnCount: Int, totalCount: Int) -> some View {
        let gold = Color(rgba: palette.accentGold)

        return ZStack {
            Canvas { context, size in
                var arc = Path()
                let startY = size.height - 2
                let peakY: CGFloat = 3
                arc.move(to: CGPoint(x: 16, y: startY))
                arc.addQuadCurve(
                    to: CGPoint(x: size.width - 16, y: startY),
                    control: CGPoint(x: size.width * 0.5, y: peakY)
                )
                context.stroke(
                    arc,
                    with: .linearGradient(
                        Gradient(colors: [
                            gold.opacity(0.0),
                            gold.opacity(0.42),
                            gold.opacity(0.75),
                            gold.opacity(0.42),
                            gold.opacity(0.0),
                        ]),
                        startPoint: CGPoint(x: 16, y: size.height * 0.5),
                        endPoint: CGPoint(x: size.width - 16, y: size.height * 0.5)
                    ),
                    style: StrokeStyle(lineWidth: 1.0)
                )
            }

            HStack(spacing: 6) {
                ForEach(0..<max(1, min(totalCount, 10)), id: \.self) { idx in
                    let isLit = idx < drawnCount
                    Circle()
                        .fill(isLit ? gold : gold.opacity(0.24))
                        .frame(width: isLit ? 5 : 3.5, height: isLit ? 5 : 3.5)
                        .shadow(color: isLit ? gold.opacity(0.65) : .clear, radius: 3)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 3)
            .background(
                Capsule(style: .continuous)
                    .fill(Color(rgba: palette.canvasBottom).opacity(0.92))
            )
            .offset(y: 1)
        }
    }

    @ViewBuilder
    private func altarPedestalSlot(
        session: ActiveRitualSession,
        slotIdx: Int,
        totalSlots: Int,
        currentSlotIndex: Int,
        spotlightIdx: Int?
    ) -> some View {
        let coordSpaceName = Self.sanctuaryCoordSpace
        let cardSize = pedestalCardDimensions(for: totalSlots)
        let labelWidth = cardSize.width + 12
        let fanAngle = pedestalArcAngleDegrees(slotIndex: slotIdx, totalSlots: totalSlots)
        let shortRole = resolvedSlotBadgeTitle(session: session, positionIndex: slotIdx)
        let drawnForSlot = session.drawnCards.first(where: { $0.positionIndex == slotIdx })
        let isCurrentTarget = (slotIdx == currentSlotIndex && drawnForSlot == nil)
        let isFocused = (spotlightIdx == slotIdx && drawnForSlot != nil)
        let isMidFlightDestination = (activeFlipCeremony?.targetSlotIndex == slotIdx && ceremonyPhase != .idle)
        let isJustLanded = (justLandedSlotIndex == slotIdx)
        let goldColor = Color(rgba: palette.accentGold)

        if let drawnForSlot, let card = TarotDeckCatalog.card(id: drawnForSlot.cardId) {
            Button {
                store.revealCard(at: slotIdx)
            } label: {
                VStack(spacing: 5) {
                    ZStack {
                        // Golden landing ripple & convergence aura
                        if isJustLanded || isFinaleConvergenceActive {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(goldColor.opacity(isFinaleConvergenceActive ? 0.90 : 0.72), lineWidth: 1.6)
                                .frame(width: cardSize.width + 8, height: cardSize.height + 8)
                                .shadow(color: goldColor.opacity(0.55), radius: 10)
                                .transition(.scale(scale: 0.88).combined(with: .opacity))
                        }

                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(goldColor.opacity(isMidFlightDestination ? 0.14 : 0.04))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .strokeBorder(
                                        goldColor.opacity(isMidFlightDestination ? 0.82 : (isFocused ? 0.78 : 0.34)),
                                        lineWidth: isFocused || isMidFlightDestination ? 1.25 : 0.85
                                    )
                            )
                            .frame(width: cardSize.width, height: cardSize.height)

                        TarotFlippableCardView(
                            card: card,
                            orientation: drawnForSlot.orientation,
                            isRevealed: drawnForSlot.isRevealed,
                            locale: store.locale,
                            compact: true,
                            isFreshlyFlipped: isJustLanded && !isMidFlightDestination
                        )
                        .frame(width: cardSize.width, height: cardSize.height)
                        .opacity(isMidFlightDestination ? 0.0 : 1.0)
                        .scaleEffect(isJustLanded ? 1.05 : (isFinaleConvergenceActive ? 1.04 : 1.0))
                    }
                    .frame(width: cardSize.width, height: cardSize.height)
                    .rotationEffect(.degrees(fanAngle))
                    .offset(y: isFinaleConvergenceActive ? -4 : 0)
                    .shadow(
                        color: isFocused || isFinaleConvergenceActive ? goldColor.opacity(0.32) : Color.black.opacity(0.28),
                        radius: isFocused || isFinaleConvergenceActive ? 8 : 4,
                        y: 2
                    )
                    .onGeometryChange(
                        for: CGRect.self,
                        of: { proxy in proxy.frame(in: .named(coordSpaceName)) },
                        action: { newRect in
                            frameRegistry.slotFrames[slotIdx] = newRect
                        }
                    )

                    HStack(spacing: 2) {
                        Text(card.name.resolve(store.locale))
                            .tarotFont(.micro, weight: .semibold, design: .serif)
                            .foregroundStyle(
                                isFocused
                                    ? goldColor
                                    : Color(rgba: palette.textPrimary)
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.68)

                        if drawnForSlot.orientation == .reversed {
                            Text("↓")
                                .tarotFont(.micro, weight: .bold)
                                .foregroundStyle(Color(rgba: palette.accentSecondary))
                        }
                    }
                    .frame(width: labelWidth, height: 26, alignment: .top)
                    .opacity(isMidFlightDestination ? 0.30 : 1.0)
                }
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityLabel("\(shortRole) · \(card.name.resolve(store.locale))")
            .accessibilityIdentifier("tarot.draw.tray.slot.\(slotIdx)")
        } else {
            VStack(spacing: 5) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(
                            isCurrentTarget
                                ? goldColor.opacity(0.11)
                                : Color.white.opacity(0.028)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .strokeBorder(
                                    isCurrentTarget
                                        ? goldColor.opacity(0.86)
                                        : Color(rgba: palette.hairlineRing).opacity(0.55),
                                    style: StrokeStyle(
                                        lineWidth: isCurrentTarget ? 1.35 : 0.85,
                                        dash: isCurrentTarget ? [] : [3, 4]
                                    )
                                )
                        )
                        .shadow(
                            color: isCurrentTarget ? goldColor.opacity(0.28) : .clear,
                            radius: 8
                        )

                    VStack(spacing: 4) {
                        if isCurrentTarget {
                            Text("✦")
                                .tarotFont(.micro, weight: .bold)
                                .foregroundStyle(goldColor)
                        }
                        Text(romanNumeral(for: slotIdx + 1))
                            .tarotFont(.support, weight: isCurrentTarget ? .bold : .medium, design: .serif)
                            .foregroundStyle(
                                isCurrentTarget
                                    ? goldColor
                                    : Color(rgba: palette.textMuted).opacity(0.58)
                            )
                    }
                }
                .frame(width: cardSize.width, height: cardSize.height)
                .rotationEffect(.degrees(fanAngle))
                .onGeometryChange(
                    for: CGRect.self,
                    of: { proxy in proxy.frame(in: .named(coordSpaceName)) },
                    action: { newRect in
                        frameRegistry.slotFrames[slotIdx] = newRect
                    }
                )

                Text(formattedPedestalRoleLabel(shortRole))
                    .tarotFont(.micro, weight: isCurrentTarget ? .bold : .regular)
                    .foregroundStyle(
                        isCurrentTarget
                            ? goldColor
                            : Color(rgba: palette.textMuted).opacity(0.76)
                    )
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.66)
                    .frame(width: labelWidth, height: 26, alignment: .top)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(shortRole)
            .accessibilityIdentifier("tarot.draw.tray.slot.\(slotIdx)")
        }
    }

    @ViewBuilder
    private func altarFooterWhisperBar(
        session: ActiveRitualSession,
        allCardsDrawn: Bool,
        spotlightDrawn: DrawnCard?,
        spotlightCard: TarotCard?
    ) -> some View {
        let goldColor = Color(rgba: palette.accentGold)

        if allCardsDrawn {
            Button {
                cancelActiveFlipCeremony()
                store.finishDeferredFanDrawIfReady()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                    Text(TarotStrings.altarEnterRevelationCTA.resolve(store.locale))
                        .lineLimit(1)
                    Image(systemName: "arrow.right")
                }
                .tarotFont(.micro, weight: .bold)
                .foregroundStyle(Color(rgba: palette.canvasBottom))
                .padding(.horizontal, 14)
                .padding(.vertical, 5)
                .background(
                    Capsule(style: .continuous)
                        .fill(goldColor)
                        .shadow(color: goldColor.opacity(0.45), radius: 8)
                )
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
            .accessibilityIdentifier("tarot.draw.justFlippedBanner")
        } else if let spotlightDrawn, let spotlightCard {
            let adviceOneLiner = spotlightCard.meaning(for: spotlightDrawn.orientation).advice.resolve(store.locale)

            HStack(spacing: 5) {
                Text("✦")
                    .tarotFont(.micro, weight: .bold)
                    .foregroundStyle(goldColor)

                Text("\(spotlightCard.name.resolve(store.locale))（\(spotlightDrawn.orientation.localizedName.resolve(store.locale))）· \(adviceOneLiner)")
                    .tarotFont(.micro, weight: .medium)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("tarot.draw.justFlippedBanner")
        } else {
            Text(TarotStrings.altarWhisperHint.resolve(store.locale))
                .tarotFont(.micro)
                .foregroundStyle(Color(rgba: palette.textMuted).opacity(0.72))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    // MARK: - Single-Identity 180° Two-Sided 3D Flip & Parabolic Trajectory Flight Overlay

    private func centerStage3DFlipOverlay(ceremony: ActiveCardFlipCeremony) -> some View {
        let goldColor = Color(rgba: palette.accentGold)
        let elemColor = Color(rgba: palette.elementTint(for: ceremony.card.element))
        let isFocusingCenter = (ceremonyPhase == .liftingAndFlipping)
        let showCenterCrest = (isFocusingCenter && ceremonyFlipDegrees >= 88.0)
        let baseCardSize = CGSize(width: 156, height: 254)

        return ZStack {
            Color.black
                .opacity(isFocusingCenter ? 0.38 : 0.0)
                .ignoresSafeArea()

            if isFocusingCenter {
                Circle()
                    .strokeBorder(
                        LinearGradient(
                            colors: [goldColor.opacity(0.68), elemColor.opacity(0.50), goldColor.opacity(0.16)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.3
                    )
                    .frame(width: 232, height: 232)
                    .background(
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [goldColor.opacity(0.18), elemColor.opacity(0.07), .clear],
                                    center: .center,
                                    startRadius: 10,
                                    endRadius: 120
                                )
                            )
                    )
                    .position(x: ceremony.centerRect.midX, y: ceremony.centerRect.midY)
                    .transition(.scale(scale: 0.85).combined(with: .opacity))
            }

            // Single persistent structural view identity throughout Lift -> 180° 3D Flip -> Parabolic Flight into Altar Pedestal
            TarotTwoSided3DCardFlipView(
                flipDegrees: ceremonyFlipDegrees,
                perspective: 0.48,
                cornerRadius: TarotRadius.card,
                sheenTint: goldColor
            ) {
                TarotCardBackView(
                    compact: false,
                    isHighlighted: true
                )
            } front: {
                ProceduralTarotCardFaceView(
                    card: ceremony.card,
                    orientation: ceremony.drawnCard.orientation,
                    locale: store.locale,
                    compact: false
                )
            }
            .shadow(
                color: goldColor.opacity(isFocusingCenter ? 0.42 : 0.24),
                radius: isFocusingCenter ? 20 : 9,
                y: isFocusingCenter ? 9 : 3
            )
            .modifier(
                CardTrajectoryFlightModifier(
                    liftProgress: ceremonyLiftProgress,
                    depositProgress: ceremonyDepositProgress,
                    baseSize: baseCardSize,
                    startRect: ceremony.startRect,
                    centerRect: ceremony.centerRect,
                    targetRect: ceremony.targetRect,
                    initialTiltDegrees: ceremony.initialTiltDegrees,
                    landingTiltDegrees: ceremony.landingTiltDegrees
                )
            )
            .id(ceremony.ceremonyId)

            if showCenterCrest {
                HStack(spacing: 6) {
                    Text("\(ceremony.card.roman) · \(ceremony.card.name.resolve(store.locale))")
                        .tarotFont(.support, weight: .bold, design: .serif)
                        .foregroundStyle(Color(rgba: palette.textPrimary))

                    Text(ceremony.drawnCard.orientation.localizedName.resolve(store.locale))
                        .tarotFont(.micro, weight: .bold)
                        .foregroundStyle(
                            ceremony.drawnCard.orientation == .upright
                                ? goldColor
                                : Color(rgba: palette.accentSecondary)
                        )
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
                .position(
                    x: ceremony.centerRect.midX,
                    y: ceremony.centerRect.maxY + 24
                )
                .transition(.opacity.combined(with: .scale(scale: 0.94)))
            }
        }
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

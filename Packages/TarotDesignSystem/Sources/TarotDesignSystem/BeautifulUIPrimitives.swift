import SwiftUI
import TarotCore
import TarotDesignTokens
import TarotKit

// MARK: - Beautiful UI Precision Primitives Adapted for Liquid Glass

/// Semantic tone for `TarotStatusPill`, following Beautiful UI's "color is a condiment" token discipline.
public enum TarotPillTone: Sendable, Equatable {
    case gold
    case positive
    case caution
    case accent
    case neutral
    case custom(RGBAColor)
}

/// Crisp capsule pill with optional leading 6pt status dot or SF Symbol, tabular numbers, and 1px hairline ring.
/// Inspired by `beautifului.dev` (`StatusPill` & `ValuePill`).
public struct TarotStatusPill: View {
    private let text: String
    private let tone: TarotPillTone
    private let showDot: Bool
    private let systemImage: String?

    @Environment(\.tarotPalette) private var palette

    public init(
        _ text: String,
        tone: TarotPillTone = .neutral,
        showDot: Bool = true,
        systemImage: String? = nil
    ) {
        self.text = text
        self.tone = tone
        self.showDot = showDot
        self.systemImage = systemImage
    }

    public var body: some View {
        let resolved = resolvedColor
        HStack(spacing: 6) {
            if let systemImage {
                Image(systemName: systemImage)
                    .tarotFont(.micro, weight: .semibold)
                    .foregroundStyle(Color(rgba: resolved))
            } else if showDot {
                Circle()
                    .fill(Color(rgba: resolved))
                    .frame(width: 6, height: 6)
            }

            Text(text)
                .tarotFont(.micro, weight: .medium, monospacedDigits: true)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .foregroundStyle(foregroundTextColor(for: resolved))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .fixedSize(horizontal: true, vertical: false)
        .background {
            Capsule(style: .continuous)
                .fill(fillColor(for: resolved))
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(borderColor(for: resolved), lineWidth: 0.9)
                )
        }
    }

    private var resolvedColor: RGBAColor {
        switch tone {
        case .gold: return palette.accentGold
        case .positive: return palette.statusPositive
        case .caution: return palette.statusCaution
        case .accent: return palette.accentSecondary
        case .neutral: return palette.textSecondary
        case .custom(let rgba): return rgba
        }
    }

    private func foregroundTextColor(for rgba: RGBAColor) -> Color {
        switch tone {
        case .neutral:
            return Color(rgba: palette.textSecondary)
        default:
            return Color(rgba: rgba)
        }
    }

    private func fillColor(for rgba: RGBAColor) -> Color {
        switch tone {
        case .neutral:
            return Color(rgba: palette.insetFieldFill)
        default:
            return Color(rgba: rgba).opacity(0.14)
        }
    }

    private func borderColor(for rgba: RGBAColor) -> Color {
        switch tone {
        case .neutral:
            return Color(rgba: palette.hairlineRing)
        default:
            return Color(rgba: rgba).opacity(0.32)
        }
    }
}

/// Equal-width segmented capsule control with a spring-animated gliding Liquid Glass thumb.
/// Inspired by `beautifului.dev` (`SegmentedControl` & `GlideMenu`), where secondary items vary by ink color rather than weight jitter.
public struct TarotGlideSegmentedControl<Option: Hashable>: View {
    public struct Segment: Identifiable {
        public let value: Option
        public let label: String
        public let systemImage: String?
        public let accessibilityId: String?
        public var id: Option { value }

        public init(
            value: Option,
            label: String,
            systemImage: String? = nil,
            accessibilityId: String? = nil
        ) {
            self.value = value
            self.label = label
            self.systemImage = systemImage
            self.accessibilityId = accessibilityId
        }
    }

    private let segments: [Segment]
    @Binding private var selection: Option
    @Environment(\.tarotPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(segments: [Segment], selection: Binding<Option>) {
        self.segments = segments
        self._selection = selection
    }

    public var body: some View {
        let spacing: CGFloat = 4
        let selectedIndex = segments.firstIndex(where: { $0.value == selection }) ?? 0

        HStack(spacing: spacing) {
            ForEach(segments) { segment in
                segmentButton(for: segment)
            }
        }
        .background {
            if !segments.isEmpty {
                GeometryReader { proxy in
                    let count = CGFloat(segments.count)
                    let totalSpacing = spacing * CGFloat(max(segments.count - 1, 0))
                    let thumbWidth = max(0, (proxy.size.width - totalSpacing) / count)

                    Capsule(style: .continuous)
                        .fill(Color(rgba: palette.glassElevatedFill))
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.22), radius: 3, x: 0, y: 1)
                        .frame(width: thumbWidth, height: proxy.size.height)
                        .offset(x: CGFloat(selectedIndex) * (thumbWidth + spacing))
                        .animation(
                            reduceMotion ? nil : .spring(response: 0.26, dampingFraction: 0.86),
                            value: selectedIndex
                        )
                }
                .allowsHitTesting(false)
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

    @ViewBuilder
    private func segmentButton(for segment: Segment) -> some View {
        let isSelected = (segment.value == selection)
        let btn = Button {
            selection = segment.value
        } label: {
            HStack(spacing: 5) {
                if let systemImage = segment.systemImage {
                    Image(systemName: systemImage)
                        .tarotFont(.micro, weight: .semibold)
                }
                Text(segment.label)
                    .tarotFont(.support, weight: isSelected ? .semibold : .medium)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(
                isSelected
                    ? Color(rgba: palette.textPrimary)
                    : Color(rgba: palette.textMuted)
            )
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .padding(.horizontal, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)

        if let accessibilityId = segment.accessibilityId {
            btn.accessibilityIdentifier(accessibilityId)
        } else {
            btn
        }
    }
}

/// Tactile multi-bar confidence / complexity signal meter.
/// Inspired by `beautifului.dev` (`RecommendationCard` signal meter).
public struct TarotSignalMeter: View {
    private let filledBars: Int
    private let totalBars: Int
    private let tint: RGBAColor?

    @Environment(\.tarotPalette) private var palette

    public init(filledBars: Int, totalBars: Int = 3, tint: RGBAColor? = nil) {
        self.totalBars = max(1, totalBars)
        self.filledBars = min(max(0, filledBars), max(1, totalBars))
        self.tint = tint
    }

    public var body: some View {
        let activeColor = Color(rgba: tint ?? palette.accentGold)
        HStack(alignment: .bottom, spacing: 2.5) {
            ForEach(0..<totalBars, id: \.self) { bar in
                let barHeight = CGFloat(6 + bar * 2)
                Capsule(style: .continuous)
                    .fill(bar < filledBars ? activeColor : Color(rgba: palette.hairlineRing))
                    .frame(width: 3.2, height: barHeight)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Compact circular progress ring with rounded stroke cap and hairline track.
/// Inspired by `beautifului.dev` (`ProgressRing`).
public struct TarotProgressRing: View {
    private let progress: Double
    private let size: CGFloat
    private let lineWidth: CGFloat
    private let tint: RGBAColor?

    @Environment(\.tarotPalette) private var palette

    public init(
        progress: Double,
        size: CGFloat = 24,
        lineWidth: CGFloat = 2.6,
        tint: RGBAColor? = nil
    ) {
        self.progress = min(1.0, max(0.0, progress))
        self.size = size
        self.lineWidth = lineWidth
        self.tint = tint
    }

    public var body: some View {
        let strokeColor = Color(rgba: tint ?? palette.accentGold)
        ZStack {
            Circle()
                .stroke(Color(rgba: palette.hairlineRing), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    strokeColor,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
        }
        .frame(width: size, height: size)
    }
}

/// Structured card section header with hairline bottom divider (`primitive-card-bar border-b border-line`)
/// and optional trailing step badge or status pill (`1 / 4`, `92%`, etc.).
/// Inspired by `beautifului.dev` (`Foundations` Tile & `ApprovalCard`).
public struct TarotCardHeaderBar<Trailing: View>: View {
    private let title: String
    private let systemImage: String?
    private let trailing: Trailing

    @Environment(\.tarotPalette) private var palette

    public init(
        title: String,
        systemImage: String? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.systemImage = systemImage
        self.trailing = trailing()
    }

    public var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .tarotFont(.control, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                }
                Text(title)
                    .tarotFont(.control, weight: .semibold)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                Spacer(minLength: 8)
                trailing
            }

            Rectangle()
                .fill(Color(rgba: palette.cardDivider))
                .frame(height: 1)
        }
    }
}

public extension TarotCardHeaderBar where Trailing == EmptyView {
    init(title: String, systemImage: String? = nil) {
        self.init(title: title, systemImage: systemImage) {
            EmptyView()
        }
    }
}

/// Collapsible reasoning & streaming synthesis drawer primitive reserved for the dormant AI Consultation capability.
/// Modeled on `beautifului.dev`'s `ThinkingState` + `StreamingText`; strictly unmounted when `shouldShowAIConsultationEntry == false`.
public struct TarotDormantAIThinkingDrawer: View {
    private let headline: String
    private let reasoningSteps: [String]
    private let streamedAnswer: String
    @State private var isReasoningExpanded: Bool = false

    @Environment(\.tarotPalette) private var palette

    public init(headline: String, reasoningSteps: [String], streamedAnswer: String) {
        self.headline = headline
        self.reasoningSteps = reasoningSteps
        self.streamedAnswer = streamedAnswer
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            Button {
                withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) {
                    isReasoningExpanded.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    TarotStatusPill(headline, tone: .accent, showDot: true)
                    Spacer()
                    Image(systemName: isReasoningExpanded ? "chevron.up" : "chevron.down")
                        .tarotFont(.micro, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                }
            }
            .buttonStyle(.plain)

            if isReasoningExpanded && !reasoningSteps.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(reasoningSteps.enumerated()), id: \.offset) { idx, step in
                        HStack(alignment: .top, spacing: 8) {
                            Text("\(idx + 1).")
                                .tarotFont(.support, weight: .medium, monospacedDigits: true)
                                .foregroundStyle(Color(rgba: palette.textMuted))
                            Text(step)
                                .tarotFont(.support)
                                .foregroundStyle(Color(rgba: palette.textSecondary))
                        }
                    }
                }
                .padding(TarotSpacing.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                        .fill(Color(rgba: palette.insetFieldFill))
                )
            }

            if !streamedAnswer.isEmpty {
                Text(streamedAnswer)
                    .tarotFont(.body)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
            }
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
    }
}

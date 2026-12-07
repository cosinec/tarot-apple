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
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(Color(rgba: resolved))
            } else if showDot {
                Circle()
                    .fill(Color(rgba: resolved))
                    .frame(width: 6, height: 6)
            }

            Text(text)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .foregroundStyle(foregroundTextColor(for: resolved))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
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
        public var id: Option { value }

        public init(value: Option, label: String, systemImage: String? = nil) {
            self.value = value
            self.label = label
            self.systemImage = systemImage
        }
    }

    private let segments: [Segment]
    @Binding private var selection: Option
    @Namespace private var glideNamespace
    @Environment(\.tarotPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(segments: [Segment], selection: Binding<Option>) {
        self.segments = segments
        self._selection = selection
    }

    public var body: some View {
        HStack(spacing: 4) {
            ForEach(segments) { segment in
                let isSelected = (segment.value == selection)
                Button {
                    if reduceMotion {
                        selection = segment.value
                    } else {
                        withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) {
                            selection = segment.value
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        if let systemImage = segment.systemImage {
                            Image(systemName: systemImage)
                                .font(.system(size: 11.5, weight: .semibold))
                        }
                        Text(segment.label)
                            .font(.system(size: 12.5, weight: .medium, design: .rounded))
                            .lineLimit(1)
                    }
                    .foregroundStyle(
                        isSelected
                            ? Color(rgba: palette.textPrimary)
                            : Color(rgba: palette.textMuted)
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .padding(.horizontal, 10)
                    .background {
                        if isSelected {
                            Capsule(style: .continuous)
                                .fill(Color(rgba: palette.glassElevatedFill))
                                .overlay(
                                    Capsule(style: .continuous)
                                        .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                                )
                                .shadow(color: Color.black.opacity(0.22), radius: 3, x: 0, y: 1)
                                .matchedGeometryEffect(id: "tarot.glide.thumb", in: glideNamespace)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color(rgba: palette.accentGold))
                }
                Text(title)
                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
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
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(rgba: palette.textMuted))
                }
            }
            .buttonStyle(.plain)

            if isReasoningExpanded && !reasoningSteps.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(reasoningSteps.enumerated()), id: \.offset) { idx, step in
                        HStack(alignment: .top, spacing: 8) {
                            Text("\(idx + 1).")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(Color(rgba: palette.textMuted))
                            Text(step)
                                .font(.system(.caption, design: .rounded))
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
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.textPrimary))
            }
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
    }
}

import SwiftUI
import TarotCore
import TarotDesignTokens
import TarotKit

public enum GlassSurfaceStyle: Sendable {
    case card
    case elevated
    case pill
    case hero
}

/// Adaptive iOS 26 / macOS 26 Liquid Glass surface modifier with graceful frosted material & high-contrast fallbacks.
public struct LiquidGlassSurfaceModifier: ViewModifier {
    private let style: GlassSurfaceStyle
    private let cornerRadius: CGFloat
    private let tintOverride: RGBAColor?

    @Environment(\.tarotPalette) private var palette
    @Environment(\.tarotIsModalSheet) private var isModalSheet
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    public init(
        style: GlassSurfaceStyle = .card,
        cornerRadius: CGFloat = TarotRadius.md,
        tintOverride: RGBAColor? = nil
    ) {
        self.style = style
        self.cornerRadius = cornerRadius
        self.tintOverride = tintOverride
    }

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if reduceTransparency {
            content
                .background(shape.fill(Color(rgba: palette.opaqueFallbackSurface)))
                .overlay(
                    shape.strokeBorder(
                        Color(rgba: palette.accentGold).opacity(0.32),
                        lineWidth: 1
                    )
                )
        } else if isModalSheet {
            modalSheetLightweightSurface(content: content, shape: shape)
        } else {
            applyAdaptiveGlass(to: content, shape: shape)
        }
    }

    /// Lightweight GPU-friendly surface used inside sliding modal `.sheet`s to avoid stacked live backdrop sampling and multi-pass Gaussian shadows during presentation transitions.
    @ViewBuilder
    private func modalSheetLightweightSurface(
        content: Content,
        shape: RoundedRectangle
    ) -> some View {
        let tintColor = Color(rgba: tintOverride ?? baseFillToken)
        content
            .background {
                shape.fill(
                    LinearGradient(
                        colors: [
                            Color(rgba: palette.opaqueFallbackSurface).opacity(0.92),
                            tintColor.opacity(style == .hero ? 0.52 : 0.36),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            }
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        colors: [
                            Color(rgba: palette.glassSpecularTop).opacity(0.68),
                            Color(rgba: palette.hairlineRing),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.0
                )
            )
    }

    @ViewBuilder
    private func applyAdaptiveGlass(
        to content: Content,
        shape: RoundedRectangle
    ) -> some View {
        let tintColor = Color(rgba: tintOverride ?? baseFillToken)
        #if compiler(>=6.2)
        if #available(iOS 26.0, macOS 26.0, *) {
            content
                .background {
                    shape
                        .fill(tintColor.opacity(0.28))
                        .glassEffect(.regular, in: shape)
                }
                .overlay(specularRimOverlay(shape: shape))
                .shadow(color: Color.black.opacity(shadowOpacity), radius: shadowRadius, x: 0, y: ambientOffsetY)
        } else {
            frostedFallback(content: content, shape: shape, tintColor: tintColor)
        }
        #else
        frostedFallback(content: content, shape: shape, tintColor: tintColor)
        #endif
    }

    @ViewBuilder
    private func frostedFallback(
        content: Content,
        shape: RoundedRectangle,
        tintColor: Color
    ) -> some View {
        content
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(
                        LinearGradient(
                            colors: [
                                tintColor.opacity(style == .hero ? 0.56 : 0.42),
                                Color(rgba: palette.canvasBottom).opacity(0.38),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
            }
            .overlay(specularRimOverlay(shape: shape))
            .shadow(color: Color.black.opacity(shadowOpacity), radius: shadowRadius, x: 0, y: ambientOffsetY)
    }

    private func specularRimOverlay(shape: RoundedRectangle) -> some View {
        ZStack {
            // Continuous 1px Beautiful UI hairline ring dissolving into the shadow perimeter
            shape.strokeBorder(
                Color(rgba: palette.hairlineRing),
                lineWidth: 1.0
            )
            // Subtle top-leading Liquid Glass specular catchlight
            shape.strokeBorder(
                LinearGradient(
                    colors: [
                        Color(rgba: palette.glassSpecularTop).opacity(0.85),
                        Color(rgba: palette.accentGold).opacity(style == .hero ? 0.36 : 0.14),
                        Color.clear,
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: style == .hero ? 1.2 : 0.9
            )
        }
    }

    private var baseFillToken: RGBAColor {
        switch style {
        case .card, .pill:
            return palette.glassFill
        case .elevated, .hero:
            return palette.glassElevatedFill
        }
    }

    private var contactShadowOpacity: Double {
        switch style {
        case .pill: return 0.14
        case .card: return 0.18
        case .elevated, .hero: return 0.24
        }
    }

    private var shadowOpacity: Double {
        switch style {
        case .pill: return 0.16
        case .card: return 0.22
        case .elevated, .hero: return 0.32
        }
    }

    private var shadowRadius: CGFloat {
        switch style {
        case .pill: return 6
        case .card: return 14
        case .elevated, .hero: return 24
        }
    }

    private var ambientOffsetY: CGFloat {
        switch style {
        case .pill: return 2
        case .card: return 6
        case .elevated, .hero: return 10
        }
    }
}

public extension View {
    func tarotGlassSurface(
        _ style: GlassSurfaceStyle = .card,
        cornerRadius: CGFloat = TarotRadius.md,
        tint: RGBAColor? = nil
    ) -> some View {
        modifier(
            LiquidGlassSurfaceModifier(
                style: style,
                cornerRadius: cornerRadius,
                tintOverride: tint
            )
        )
    }
}

/// Luminous tactile button style with subtle scale response and celestial gold rim.
public struct LiquidGlassPrimaryButtonStyle: ButtonStyle {
    @Environment(\.tarotPalette) private var palette
    private let isProminent: Bool

    public init(isProminent: Bool = true) {
        self.isProminent = isProminent
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .tarotFont(.control, weight: .semibold)
            .foregroundStyle(
                isProminent
                    ? Color(rgba: palette.canvasBottom)
                    : Color(rgba: palette.textPrimary)
            )
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background {
                if isProminent {
                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(rgba: palette.accentGold),
                                    Color(rgba: palette.accentGold).opacity(0.84),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(Color.white.opacity(0.45), lineWidth: 1)
                        )
                        .shadow(
                            color: Color(rgba: palette.accentGold).opacity(0.35),
                            radius: 14,
                            x: 0,
                            y: 6
                        )
                } else {
                    Capsule(style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(
                                    Color(rgba: palette.glassSpecularTop),
                                    lineWidth: 1
                                )
                        )
                }
            }
            .contentShape(Capsule(style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.965 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.24, dampingFraction: 0.78), value: configuration.isPressed)
    }
}

/// Full-bounds tactile button style for Liquid Glass cards, topic chips, preset rows, and icon pills.
/// Enforces `.contentShape(Rectangle())` so taps on padding, `Spacer()` regions, and translucent materials
/// always register reliably on iOS and iPadOS while providing subtle spring press feedback.
public struct LiquidGlassInteractiveButtonStyle: ButtonStyle {
    private let pressedScale: CGFloat

    public init(pressedScale: CGFloat = 0.975) {
        self.pressedScale = pressedScale
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(Rectangle())
            .scaleEffect(configuration.isPressed ? pressedScale : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.80), value: configuration.isPressed)
    }
}

/// Compact frosted glass pill badge for elements, orientation, and astrological metadata.
public struct TarotGlassBadge: View {
    private let text: String
    private let systemImage: String?
    private let tint: RGBAColor?

    @Environment(\.tarotPalette) private var palette

    public init(text: String, systemImage: String? = nil, tint: RGBAColor? = nil) {
        self.text = text
        self.systemImage = systemImage
        self.tint = tint
    }

    public var body: some View {
        HStack(spacing: 5) {
            if let systemImage {
                Image(systemName: systemImage)
                    .tarotFont(.micro, weight: .semibold)
            }
            Text(text)
                .tarotFont(.micro, weight: .medium)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .foregroundStyle(Color(rgba: tint ?? palette.accentGold))
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background {
            Capsule(style: .continuous)
                .fill(Color(rgba: tint ?? palette.accentGold).opacity(0.14))
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(
                            Color(rgba: tint ?? palette.accentGold).opacity(0.36),
                            lineWidth: 0.9
                        )
                )
        }
    }
}

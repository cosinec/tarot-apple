import SwiftUI
import TarotCore
import TarotDesignTokens
import TarotKit

public extension Color {
    init(rgba: RGBAColor) {
        self.init(
            .sRGB,
            red: rgba.red,
            green: rgba.green,
            blue: rgba.blue,
            opacity: rgba.alpha
        )
    }
}

private struct TarotPaletteEnvironmentKey: EnvironmentKey {
    static let defaultValue: CelestialPalette = .palette(for: .aetherAbyss)
}

private struct TarotFontScaleEnvironmentKey: EnvironmentKey {
    static let defaultValue: TarotFontScale = .standard
}

private struct TarotDeckEditionEnvironmentKey: EnvironmentKey {
    static let defaultValue: TarotDeckEdition = .classicWaite
}

private struct TarotModalSheetEnvironmentKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

public extension EnvironmentValues {
    var tarotPalette: CelestialPalette {
        get { self[TarotPaletteEnvironmentKey.self] }
        set { self[TarotPaletteEnvironmentKey.self] = newValue }
    }

    var tarotFontScale: TarotFontScale {
        get { self[TarotFontScaleEnvironmentKey.self] }
        set { self[TarotFontScaleEnvironmentKey.self] = newValue }
    }

    var tarotDeckEdition: TarotDeckEdition {
        get { self[TarotDeckEditionEnvironmentKey.self] }
        set { self[TarotDeckEditionEnvironmentKey.self] = newValue }
    }

    var tarotIsModalSheet: Bool {
        get { self[TarotModalSheetEnvironmentKey.self] }
        set { self[TarotModalSheetEnvironmentKey.self] = newValue }
    }
}

/// Unified typography modifier reactive to the user's `TarotFontScale` preference.
public struct TarotScaledFontModifier: ViewModifier {
    private let style: TarotTextStyle
    private let weightOverride: Font.Weight?
    private let designOverride: Font.Design?
    private let monospacedDigits: Bool
    private let isItalic: Bool

    @Environment(\.tarotFontScale) private var fontScale

    public init(
        style: TarotTextStyle,
        weight: Font.Weight? = nil,
        design: Font.Design? = nil,
        monospacedDigits: Bool = false,
        italic: Bool = false
    ) {
        self.style = style
        self.weightOverride = weight
        self.designOverride = design
        self.monospacedDigits = monospacedDigits
        self.isItalic = italic
    }

    @ViewBuilder
    public func body(content: Content) -> some View {
        let size = CGFloat(TarotTypography.pointSize(for: style, scale: fontScale))
        let spacing = CGFloat(TarotTypography.lineSpacing(for: style, scale: fontScale))
        let resolvedFont: Font = {
            var f = Font.system(
                size: size,
                weight: weightOverride ?? defaultWeight,
                design: designOverride ?? defaultDesign
            )
            if monospacedDigits {
                f = f.monospacedDigit()
            }
            if isItalic {
                f = f.italic()
            }
            return f
        }()

        switch style {
        case .heroTitle, .sectionTitle, .cardTitle, .leadBody, .body:
            content
                .font(resolvedFont)
                .lineSpacing(spacing)
        case .control, .support, .micro:
            // Omit paragraph `.lineSpacing` on compact chrome/control tokens so SwiftUI
            // single-line `.minimumScaleFactor(...)` shrinks cleanly instead of truncating with `...`.
            content
                .font(resolvedFont)
        }
    }

    private var defaultWeight: Font.Weight {
        switch style {
        case .heroTitle, .sectionTitle, .cardTitle:
            return .bold
        case .leadBody:
            return .medium
        case .body, .support:
            return .regular
        case .control, .micro:
            return .semibold
        }
    }

    private var defaultDesign: Font.Design {
        TarotTypography.usesSerifByDefault(style) ? .serif : .rounded
    }
}

public extension View {
    func tarotFont(
        _ style: TarotTextStyle,
        weight: Font.Weight? = nil,
        design: Font.Design? = nil,
        monospacedDigits: Bool = false,
        italic: Bool = false
    ) -> some View {
        modifier(
            TarotScaledFontModifier(
                style: style,
                weight: weight,
                design: design,
                monospacedDigits: monospacedDigits,
                italic: italic
            )
        )
    }
}

/// Root theme container supplying Liquid Glass celestial palette tokens, unified font scaling, and deep starlight backdrop.
public struct TarotThemeContainer<Content: View>: View {
    private let preferences: TarotUserPreferences
    private let isSheetPresentation: Bool
    private let content: Content

    public init(
        preferences: TarotUserPreferences,
        isSheetPresentation: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self.preferences = preferences
        self.isSheetPresentation = isSheetPresentation
        self.content = content()
    }

    public var body: some View {
        let palette = CelestialPalette.palette(for: preferences.themePreset)
        ZStack {
            if isSheetPresentation {
                TarotModalSheetBackground(palette: palette)
                    .ignoresSafeArea()
            } else {
                NebulaStarfieldBackground(palette: palette)
                    .ignoresSafeArea()
            }
            content
        }
        .environment(\.tarotPalette, palette)
        .environment(\.tarotFontScale, preferences.fontScale)
        .environment(\.tarotDeckEdition, preferences.deckEdition)
        .environment(\.tarotIsModalSheet, isSheetPresentation)
        .preferredColorScheme(.dark)
    }
}

/// Lightweight GPU-friendly celestial backdrop for modal `.sheet`s and full-screen overlays.
/// Avoids mounting a second `GeometryReader` + large radial circles + 46-star `Canvas` during presentation transitions.
public struct TarotModalSheetBackground: View {
    public let palette: CelestialPalette

    public init(palette: CelestialPalette) {
        self.palette = palette
    }

    public var body: some View {
        LinearGradient(
            colors: [
                Color(rgba: palette.canvasTop),
                Color(rgba: palette.canvasMid),
                Color(rgba: palette.canvasBottom),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(alignment: .topLeading) {
            LinearGradient(
                colors: [
                    Color(rgba: palette.nebulaGlowPrimary).opacity(0.42),
                    Color.clear,
                ],
                startPoint: .topLeading,
                endPoint: .center
            )
            .allowsHitTesting(false)
        }
    }
}

/// Procedural multi-layered cosmic nebula and subtle starlight dust canvas.
public struct NebulaStarfieldBackground: View {
    public let palette: CelestialPalette
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    public init(palette: CelestialPalette) {
        self.palette = palette
    }

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(rgba: palette.canvasTop),
                    Color(rgba: palette.canvasMid),
                    Color(rgba: palette.canvasBottom),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            if !reduceTransparency {
                GeometryReader { proxy in
                    let width = max(proxy.size.width, 320)
                    let height = max(proxy.size.height, 480)

                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color(rgba: palette.nebulaGlowPrimary),
                                        Color.clear,
                                    ],
                                    center: .center,
                                    startRadius: 12,
                                    endRadius: width * 0.62
                                )
                            )
                            .frame(width: width * 1.1, height: width * 1.1)
                            .position(x: width * 0.2, y: height * 0.16)

                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color(rgba: palette.nebulaGlowSecondary),
                                        Color.clear,
                                    ],
                                    center: .center,
                                    startRadius: 12,
                                    endRadius: width * 0.56
                                )
                            )
                            .frame(width: width * 0.95, height: width * 0.95)
                            .position(x: width * 0.84, y: height * 0.72)

                        StarDustCanvas(accent: Color(rgba: palette.accentGold))
                            .opacity(0.55)
                    }
                    .drawingGroup()
                }
                .allowsHitTesting(false)
            }
        }
    }
}

private struct StarDustCanvas: View {
    let accent: Color

    var body: some View {
        Canvas { context, size in
            guard size.width > 0, size.height > 0 else { return }
            let starCount = 46
            for idx in 0..<starCount {
                let seedA = Double((idx * 73 + 19) % 101) / 101.0
                let seedB = Double((idx * 41 + 53) % 97) / 97.0
                let x = seedA * size.width
                let y = seedB * size.height
                let radius = (idx % 7 == 0) ? 1.8 : ((idx % 3 == 0) ? 1.2 : 0.8)
                let alpha = (idx % 5 == 0) ? 0.65 : 0.28
                let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                context.fill(
                    Path(ellipseIn: rect),
                    with: .color((idx % 6 == 0 ? accent : .white).opacity(alpha))
                )
            }
        }
    }
}

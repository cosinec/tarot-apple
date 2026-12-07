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

public extension EnvironmentValues {
    var tarotPalette: CelestialPalette {
        get { self[TarotPaletteEnvironmentKey.self] }
        set { self[TarotPaletteEnvironmentKey.self] = newValue }
    }
}

/// Root theme container supplying Liquid Glass celestial palette tokens and deep starlight backdrop.
public struct TarotThemeContainer<Content: View>: View {
    private let preferences: TarotUserPreferences
    private let content: Content

    public init(
        preferences: TarotUserPreferences,
        @ViewBuilder content: () -> Content
    ) {
        self.preferences = preferences
        self.content = content()
    }

    public var body: some View {
        let palette = CelestialPalette.palette(for: preferences.themePreset)
        ZStack {
            NebulaStarfieldBackground(palette: palette)
                .ignoresSafeArea()
            content
        }
        .environment(\.tarotPalette, palette)
        .preferredColorScheme(.dark)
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

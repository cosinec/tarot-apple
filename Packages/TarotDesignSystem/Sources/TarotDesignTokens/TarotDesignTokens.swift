import Foundation
import TarotCore
import TarotKit

/// Pure sRGB color value with WCAG 2.1 relative luminance and contrast math.
public struct RGBAColor: Sendable, Equatable, Codable {
    public let red: Double
    public let green: Double
    public let blue: Double
    public let alpha: Double

    public init(red: Double, green: Double, blue: Double, alpha: Double = 1.0) {
        self.red = min(1.0, max(0.0, red))
        self.green = min(1.0, max(0.0, green))
        self.blue = min(1.0, max(0.0, blue))
        self.alpha = min(1.0, max(0.0, alpha))
    }

    public init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }

    /// WCAG 2.1 relative luminance in linear sRGB space.
    public var relativeLuminance: Double {
        func linearize(_ channel: Double) -> Double {
            if channel <= 0.03928 {
                return channel / 12.92
            }
            return pow((channel + 0.055) / 1.055, 2.4)
        }
        let r = linearize(red)
        let g = linearize(green)
        let b = linearize(blue)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    /// WCAG 2.1 contrast ratio (`1.0 ... 21.0`).
    public func contrastRatio(against other: RGBAColor) -> Double {
        let l1 = max(relativeLuminance, other.relativeLuminance)
        let l2 = min(relativeLuminance, other.relativeLuminance)
        return (l1 + 0.05) / (l2 + 0.05)
    }
}

/// Complete Liquid Glass celestial palette tokens for a theme preset.
public struct CelestialPalette: Sendable, Equatable {
    public let preset: CelestialThemePreset
    public let canvasTop: RGBAColor
    public let canvasMid: RGBAColor
    public let canvasBottom: RGBAColor
    public let nebulaGlowPrimary: RGBAColor
    public let nebulaGlowSecondary: RGBAColor
    public let glassFill: RGBAColor
    public let glassElevatedFill: RGBAColor
    public let glassSpecularTop: RGBAColor
    public let glassSpecularBottom: RGBAColor
    public let opaqueFallbackSurface: RGBAColor
    public let accentGold: RGBAColor
    public let accentSecondary: RGBAColor
    public let textPrimary: RGBAColor
    public let textSecondary: RGBAColor
    public let textMuted: RGBAColor
    /// Beautiful UI continuous hairline perimeter ring (`0 0 0 1px oklch(1 0 0 / 0.12..0.15)`).
    public let hairlineRing: RGBAColor
    /// Beautiful UI crisp internal card header divider (`border-line`).
    public let cardDivider: RGBAColor
    /// Recessed inset surface for segmented tracks & search fields.
    public let insetFieldFill: RGBAColor
    /// Semantic condiment accents (`Color is a condiment — dots, pills and one primary action`).
    public let statusPositive: RGBAColor
    public let statusCaution: RGBAColor

    public static func palette(for preset: CelestialThemePreset) -> CelestialPalette {
        switch preset {
        case .aetherAbyss:
            return CelestialPalette(
                preset: .aetherAbyss,
                canvasTop: RGBAColor(hex: 0x070B1E),
                canvasMid: RGBAColor(hex: 0x0E1538),
                canvasBottom: RGBAColor(hex: 0x050713),
                nebulaGlowPrimary: RGBAColor(hex: 0x4A5FE8, alpha: 0.34),
                nebulaGlowSecondary: RGBAColor(hex: 0x9C6BFF, alpha: 0.26),
                glassFill: RGBAColor(hex: 0x1A2454, alpha: 0.36),
                glassElevatedFill: RGBAColor(hex: 0x24316E, alpha: 0.48),
                glassSpecularTop: RGBAColor(hex: 0xFFFFFF, alpha: 0.34),
                glassSpecularBottom: RGBAColor(hex: 0x99B4FF, alpha: 0.10),
                opaqueFallbackSurface: RGBAColor(hex: 0x121936),
                accentGold: RGBAColor(hex: 0xF5D287),
                accentSecondary: RGBAColor(hex: 0x8EB8FF),
                textPrimary: RGBAColor(hex: 0xF7F8FC),
                textSecondary: RGBAColor(hex: 0xCBD5F0),
                textMuted: RGBAColor(hex: 0x96A4CC),
                hairlineRing: RGBAColor(hex: 0xFFFFFF, alpha: 0.13),
                cardDivider: RGBAColor(hex: 0xFFFFFF, alpha: 0.09),
                insetFieldFill: RGBAColor(hex: 0x070A1A, alpha: 0.44),
                statusPositive: RGBAColor(hex: 0x6EE7A8),
                statusCaution: RGBAColor(hex: 0xFBB063)
            )
        case .nebulaAmethyst:
            return CelestialPalette(
                preset: .nebulaAmethyst,
                canvasTop: RGBAColor(hex: 0x140824),
                canvasMid: RGBAColor(hex: 0x23103C),
                canvasBottom: RGBAColor(hex: 0x090412),
                nebulaGlowPrimary: RGBAColor(hex: 0xB85CFF, alpha: 0.32),
                nebulaGlowSecondary: RGBAColor(hex: 0xFF7EB6, alpha: 0.22),
                glassFill: RGBAColor(hex: 0x311852, alpha: 0.38),
                glassElevatedFill: RGBAColor(hex: 0x42206B, alpha: 0.48),
                glassSpecularTop: RGBAColor(hex: 0xFFFFFF, alpha: 0.34),
                glassSpecularBottom: RGBAColor(hex: 0xE2A8FF, alpha: 0.12),
                opaqueFallbackSurface: RGBAColor(hex: 0x1C0E30),
                accentGold: RGBAColor(hex: 0xF8D59B),
                accentSecondary: RGBAColor(hex: 0xDDA6FF),
                textPrimary: RGBAColor(hex: 0xFAF6FF),
                textSecondary: RGBAColor(hex: 0xDEC9F5),
                textMuted: RGBAColor(hex: 0xAE94CC),
                hairlineRing: RGBAColor(hex: 0xFFFFFF, alpha: 0.13),
                cardDivider: RGBAColor(hex: 0xFFFFFF, alpha: 0.09),
                insetFieldFill: RGBAColor(hex: 0x0B0516, alpha: 0.44),
                statusPositive: RGBAColor(hex: 0x74E8AE),
                statusCaution: RGBAColor(hex: 0xFCC078)
            )
        case .lunarObsidian:
            return CelestialPalette(
                preset: .lunarObsidian,
                canvasTop: RGBAColor(hex: 0x090C12),
                canvasMid: RGBAColor(hex: 0x121824),
                canvasBottom: RGBAColor(hex: 0x05070B),
                nebulaGlowPrimary: RGBAColor(hex: 0x6EC6DF, alpha: 0.25),
                nebulaGlowSecondary: RGBAColor(hex: 0xD9C28F, alpha: 0.20),
                glassFill: RGBAColor(hex: 0x1B2434, alpha: 0.40),
                glassElevatedFill: RGBAColor(hex: 0x263247, alpha: 0.50),
                glassSpecularTop: RGBAColor(hex: 0xFFFFFF, alpha: 0.32),
                glassSpecularBottom: RGBAColor(hex: 0xB8D8E8, alpha: 0.10),
                opaqueFallbackSurface: RGBAColor(hex: 0x131924),
                accentGold: RGBAColor(hex: 0xEED49F),
                accentSecondary: RGBAColor(hex: 0x9ADBE8),
                textPrimary: RGBAColor(hex: 0xF5F8FA),
                textSecondary: RGBAColor(hex: 0xC6D3DF),
                textMuted: RGBAColor(hex: 0x8FA0B2),
                hairlineRing: RGBAColor(hex: 0xFFFFFF, alpha: 0.12),
                cardDivider: RGBAColor(hex: 0xFFFFFF, alpha: 0.08),
                insetFieldFill: RGBAColor(hex: 0x070A10, alpha: 0.46),
                statusPositive: RGBAColor(hex: 0x6EE7A8),
                statusCaution: RGBAColor(hex: 0xF8B86E)
            )
        case .studioSlate:
            // Inspired directly by beautifului.dev dark neutral slate + low-alpha light hairline rings
            return CelestialPalette(
                preset: .studioSlate,
                canvasTop: RGBAColor(hex: 0x11141C),
                canvasMid: RGBAColor(hex: 0x171B26),
                canvasBottom: RGBAColor(hex: 0x090B10),
                nebulaGlowPrimary: RGBAColor(hex: 0x5B8CFF, alpha: 0.20),
                nebulaGlowSecondary: RGBAColor(hex: 0xE8CFA0, alpha: 0.14),
                glassFill: RGBAColor(hex: 0x202534, alpha: 0.56),
                glassElevatedFill: RGBAColor(hex: 0x272D3F, alpha: 0.68),
                glassSpecularTop: RGBAColor(hex: 0xFFFFFF, alpha: 0.24),
                glassSpecularBottom: RGBAColor(hex: 0xFFFFFF, alpha: 0.07),
                opaqueFallbackSurface: RGBAColor(hex: 0x151923),
                accentGold: RGBAColor(hex: 0xF3D8A3),
                accentSecondary: RGBAColor(hex: 0x87B2FF),
                textPrimary: RGBAColor(hex: 0xF6F8FC),
                textSecondary: RGBAColor(hex: 0xC9D2E3),
                textMuted: RGBAColor(hex: 0x8C97AE),
                hairlineRing: RGBAColor(hex: 0xFFFFFF, alpha: 0.14),
                cardDivider: RGBAColor(hex: 0xFFFFFF, alpha: 0.09),
                insetFieldFill: RGBAColor(hex: 0x0C0F16, alpha: 0.52),
                statusPositive: RGBAColor(hex: 0x6CE5A6),
                statusCaution: RGBAColor(hex: 0xF9B469)
            )
        }
    }

    public func elementTint(for element: TarotElement) -> RGBAColor {
        switch element {
        case .fire:
            return RGBAColor(hex: 0xFF8A5B)
        case .water:
            return RGBAColor(hex: 0x67C8FF)
        case .air:
            return RGBAColor(hex: 0xC3B5FF)
        case .earth:
            return RGBAColor(hex: 0x7EE0A3)
        case .spirit:
            return accentGold
        }
    }
}

public enum TarotSpacing {
    public static let xxs: Double = 4
    public static let xs: Double = 8
    public static let sm: Double = 12
    public static let md: Double = 16
    public static let lg: Double = 22
    public static let xl: Double = 30
    public static let xxl: Double = 42
}

public enum TarotRadius {
    public static let pill: Double = 999
    public static let sm: Double = 14
    public static let md: Double = 20
    public static let lg: Double = 26
    public static let card: Double = 18
}

public enum TarotMetrics {
    /// Classical Rider-Waite-Smith golden card aspect ratio (`width / height`).
    public static let cardAspectRatio: Double = 0.605
}

/// Unified semantic typography roles eliminating jarring size cliffs across mobile screens.
/// Every screen maps text into these 8 harmonious steps (`12pt ... 21pt` at Standard scale)
/// and scales cohesively with the user's selected `TarotFontScale`.
public enum TarotTextStyle: String, Sendable, CaseIterable {
    /// Primary hero headings (`21pt` base, serif bold) — replaces oversized 28pt/22pt titles.
    case heroTitle
    /// Screen / modal / featured quote titles (`18pt` base, serif bold).
    case sectionTitle
    /// Card titles, spread names, and major subsection headers (`16pt` base, serif bold).
    case cardTitle
    /// Direct reading conclusions and primary text inputs (`15.5pt` base, rounded medium).
    case leadBody
    /// All reading prose, subtitles, preset questions, explanations, and notes (`14.5pt` base, rounded regular).
    case body
    /// Interactive buttons, card header bars, topic tiles, and toggles (`14pt` base, rounded semibold).
    case control
    /// Secondary guidance, metadata, segmented labels, and contextual hints (`13pt` base, rounded regular).
    case support
    /// Compact status pills, tab bar captions, and count badges (`12pt` base, rounded semibold).
    case micro
}

public enum TarotTypography {
    public static func basePointSize(for style: TarotTextStyle) -> Double {
        switch style {
        case .heroTitle:
            return 21.0
        case .sectionTitle:
            return 18.0
        case .cardTitle:
            return 16.0
        case .leadBody:
            return 15.5
        case .body:
            return 14.5
        case .control:
            return 14.0
        case .support:
            return 13.0
        case .micro:
            return 12.0
        }
    }

    public static func usesSerifByDefault(_ style: TarotTextStyle) -> Bool {
        switch style {
        case .heroTitle, .sectionTitle, .cardTitle:
            return true
        case .leadBody, .body, .control, .support, .micro:
            return false
        }
    }

    public static func pointSize(for style: TarotTextStyle, scale: TarotFontScale) -> Double {
        let base = basePointSize(for: style)
        let multiplier: Double
        switch style {
        case .control, .micro:
            multiplier = scale.chromeScaleFactor
        case .heroTitle, .sectionTitle, .cardTitle, .leadBody, .body, .support:
            multiplier = scale.scaleFactor
        }
        return ((base * multiplier) * 10.0).rounded() / 10.0
    }

    public static func lineSpacing(for style: TarotTextStyle, scale: TarotFontScale) -> Double {
        let baseSpacing: Double
        switch style {
        case .heroTitle:
            baseSpacing = 3.0
        case .sectionTitle, .cardTitle:
            baseSpacing = 2.5
        case .leadBody:
            baseSpacing = 4.0
        case .body:
            baseSpacing = 3.5
        case .control:
            baseSpacing = 2.0
        case .support:
            baseSpacing = 2.2
        case .micro:
            baseSpacing = 1.2
        }
        return ((baseSpacing * scale.scaleFactor) * 10.0).rounded() / 10.0
    }
}

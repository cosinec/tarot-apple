import Testing
@testable import TarotCore
@testable import TarotDesignSystem
@testable import TarotDesignTokens

@Suite("TarotDesignSystem WCAG Contrast & Palette Verification")
struct TarotDesignSystemTests {
    @Test("All 3 celestial Liquid Glass palettes satisfy WCAG 2.1 AA/AAA text and gold contrast")
    func celestialPalettesMeetWCAGContrast() {
        for preset in CelestialThemePreset.allCases {
            let palette = CelestialPalette.palette(for: preset)
            let primaryContrast = palette.textPrimary.contrastRatio(against: palette.canvasBottom)
            let secondaryContrast = palette.textSecondary.contrastRatio(against: palette.canvasBottom)
            let goldContrast = palette.accentGold.contrastRatio(against: palette.canvasBottom)
            let fallbackContrast = palette.textPrimary.contrastRatio(against: palette.opaqueFallbackSurface)

            #expect(primaryContrast >= 12.0, "Primary text must meet AAA contrast on \(preset.rawValue)")
            #expect(secondaryContrast >= 7.0, "Secondary text must meet AAA/AA+ contrast on \(preset.rawValue)")
            #expect(goldContrast >= 8.0, "Gold accent must remain crisp on \(preset.rawValue)")
            #expect(fallbackContrast >= 10.0, "Reduce-transparency fallback surface must maintain high contrast")
        }
    }

    @Test("Card aspect ratio and elemental tints cover every Tarot card")
    func elementalTintCoverage() {
        #expect(TarotMetrics.cardAspectRatio > 0.55 && TarotMetrics.cardAspectRatio < 0.70)
        let palette = CelestialPalette.palette(for: .aetherAbyss)
        for card in TarotDeckCatalog.allCards {
            let tint = palette.elementTint(for: card.element)
            #expect(tint.contrastRatio(against: palette.canvasBottom) >= 4.5)
        }
    }
}

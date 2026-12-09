import Testing
@testable import TarotCore
@testable import TarotDesignSystem
@testable import TarotDesignTokens

@Suite("TarotDesignSystem WCAG Contrast & Palette Verification")
struct TarotDesignSystemTests {
    @Test("All 4 celestial & Studio Slate Liquid Glass palettes satisfy WCAG 2.1 AA/AAA text and gold contrast")
    func celestialPalettesMeetWCAGContrast() {
        #expect(CelestialThemePreset.allCases.count == 4)
        for preset in CelestialThemePreset.allCases {
            let palette = CelestialPalette.palette(for: preset)
            let primaryContrast = palette.textPrimary.contrastRatio(against: palette.canvasBottom)
            let secondaryContrast = palette.textSecondary.contrastRatio(against: palette.canvasBottom)
            let goldContrast = palette.accentGold.contrastRatio(against: palette.canvasBottom)
            let fallbackContrast = palette.textPrimary.contrastRatio(against: palette.opaqueFallbackSurface)
            let positiveContrast = palette.statusPositive.contrastRatio(against: palette.canvasBottom)

            #expect(primaryContrast >= 12.0, "Primary text must meet AAA contrast on \(preset.rawValue)")
            #expect(secondaryContrast >= 7.0, "Secondary text must meet AAA/AA+ contrast on \(preset.rawValue)")
            #expect(goldContrast >= 8.0, "Gold accent must remain crisp on \(preset.rawValue)")
            #expect(fallbackContrast >= 10.0, "Reduce-transparency fallback surface must maintain high contrast")
            #expect(positiveContrast >= 6.0, "Status positive condiment token must stay legible on \(preset.rawValue)")
            #expect(palette.hairlineRing.alpha >= 0.10 && palette.hairlineRing.alpha <= 0.20)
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

    @Test("Unified TarotTypography maintains cohesive 8-role hierarchy and legible minimum floor across all 4 font scales")
    func unifiedTypographyHierarchyAndFontScaling() {
        let orderedStyles: [TarotTextStyle] = [
            .heroTitle,
            .sectionTitle,
            .cardTitle,
            .leadBody,
            .body,
            .control,
            .support,
            .micro,
        ]
        #expect(orderedStyles.count == TarotTextStyle.allCases.count)

        for scale in TarotFontScale.allCases {
            let sizes = orderedStyles.map { TarotTypography.pointSize(for: $0, scale: scale) }

            // Strictly descending from heroTitle down to micro — no awkward inversions or oversized cliffs
            for idx in 1..<sizes.count {
                #expect(
                    sizes[idx - 1] > sizes[idx],
                    "Expected \(orderedStyles[idx - 1]) (\(sizes[idx - 1])pt) > \(orderedStyles[idx]) (\(sizes[idx])pt) at \(scale)"
                )
            }

            // Comfortable floor & balanced top ceiling so titles never dwarf reading prose
            let heroSize = TarotTypography.pointSize(for: .heroTitle, scale: scale)
            let bodySize = TarotTypography.pointSize(for: .body, scale: scale)
            let microSize = TarotTypography.pointSize(for: .micro, scale: scale)
            #expect(microSize >= 11.0, "Smallest micro badge text must never drop below 11pt")
            #expect(heroSize / bodySize <= 1.55, "Hero title must stay balanced relative to reading body prose")

            for style in orderedStyles {
                #expect(TarotTypography.lineSpacing(for: style, scale: scale) >= 1.0)
            }
            #expect(TarotTypography.lineSpacing(for: .body, scale: scale) >= 3.0)
            #expect(TarotTypography.lineSpacing(for: .leadBody, scale: scale) >= 3.0)
        }

        // Across presets for any given style, compact < standard < large < extraLarge
        for style in orderedStyles {
            let compactPt = TarotTypography.pointSize(for: style, scale: .compact)
            let standardPt = TarotTypography.pointSize(for: style, scale: .standard)
            let largePt = TarotTypography.pointSize(for: style, scale: .large)
            let extraLargePt = TarotTypography.pointSize(for: style, scale: .extraLarge)
            #expect(compactPt < standardPt)
            #expect(standardPt < largePt)
            #expect(largePt < extraLargePt)
        }
    }
}

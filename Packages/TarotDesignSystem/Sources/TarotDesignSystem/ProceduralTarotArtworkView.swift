import SwiftUI
import TarotCore
import TarotDesignTokens
import TarotKit

/// Edition-specific color & frame styling tokens so all 4 selectable Tarot decks look unmistakably distinct.
private struct DeckEditionVisualStyle {
    let primaryTrim: Color
    let secondaryTrim: Color
    let substrateTop: Color
    let substrateBottom: Color
    let badgeFill: Color

    static func resolve(edition: TarotDeckEdition, palette: CelestialPalette) -> DeckEditionVisualStyle {
        switch edition {
        case .classicWaite:
            return DeckEditionVisualStyle(
                primaryTrim: Color(rgba: palette.accentGold),
                secondaryTrim: Color(rgba: palette.accentSecondary),
                substrateTop: Color(rgba: palette.canvasMid),
                substrateBottom: Color(rgba: palette.canvasBottom),
                badgeFill: Color(rgba: palette.canvasBottom).opacity(0.84)
            )
        case .marseilleCathedral:
            return DeckEditionVisualStyle(
                primaryTrim: Color(.sRGB, red: 0.96, green: 0.73, blue: 0.31, opacity: 1.0),
                secondaryTrim: Color(.sRGB, red: 0.91, green: 0.33, blue: 0.42, opacity: 1.0),
                substrateTop: Color(.sRGB, red: 0.14, green: 0.14, blue: 0.30, opacity: 1.0),
                substrateBottom: Color(.sRGB, red: 0.18, green: 0.08, blue: 0.17, opacity: 1.0),
                badgeFill: Color(.sRGB, red: 0.13, green: 0.07, blue: 0.15, opacity: 0.88)
            )
        case .thothAlchemy:
            return DeckEditionVisualStyle(
                primaryTrim: Color(.sRGB, red: 0.46, green: 0.90, blue: 0.96, opacity: 1.0),
                secondaryTrim: Color(.sRGB, red: 0.88, green: 0.46, blue: 0.98, opacity: 1.0),
                substrateTop: Color(.sRGB, red: 0.13, green: 0.08, blue: 0.25, opacity: 1.0),
                substrateBottom: Color(.sRGB, red: 0.05, green: 0.12, blue: 0.22, opacity: 1.0),
                badgeFill: Color(.sRGB, red: 0.07, green: 0.08, blue: 0.19, opacity: 0.88)
            )
        case .lunarMinimal:
            return DeckEditionVisualStyle(
                primaryTrim: Color(.sRGB, red: 0.88, green: 0.91, blue: 0.97, opacity: 1.0),
                secondaryTrim: Color(.sRGB, red: 0.62, green: 0.76, blue: 0.95, opacity: 1.0),
                substrateTop: Color(.sRGB, red: 0.10, green: 0.13, blue: 0.20, opacity: 1.0),
                substrateBottom: Color(.sRGB, red: 0.05, green: 0.07, blue: 0.12, opacity: 1.0),
                badgeFill: Color(.sRGB, red: 0.06, green: 0.08, blue: 0.13, opacity: 0.86)
            )
        }
    }
}

/// Procedural sacred geometry face artwork for all 78 Tarot cards across 4 selectable deck traditions.
public struct ProceduralTarotCardFaceView: View {
    public let card: TarotCard
    public let orientation: CardOrientation
    public let locale: TarotLocale
    public let compact: Bool
    public let editionOverride: TarotDeckEdition?

    @Environment(\.tarotPalette) private var palette
    @Environment(\.tarotFontScale) private var fontScale
    @Environment(\.tarotDeckEdition) private var envDeckEdition

    public init(
        card: TarotCard,
        orientation: CardOrientation = .upright,
        locale: TarotLocale = .zhCN,
        compact: Bool = false,
        edition: TarotDeckEdition? = nil
    ) {
        self.card = card
        self.orientation = orientation
        self.locale = locale
        self.compact = compact
        self.editionOverride = edition
    }

    public var body: some View {
        let edition = editionOverride ?? envDeckEdition
        let style = DeckEditionVisualStyle.resolve(edition: edition, palette: palette)
        let elemTint = palette.elementTint(for: card.element)
        let shape = RoundedRectangle(cornerRadius: compact ? 12 : TarotRadius.card, style: .continuous)

        ZStack {
            // Edition-tailored card substrate
            shape.fill(
                LinearGradient(
                    colors: [
                        style.substrateTop,
                        style.substrateBottom,
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack {
                    RadialGradient(
                        colors: [
                            Color(rgba: elemTint).opacity(edition == .lunarMinimal ? 0.20 : 0.30),
                            style.secondaryTrim.opacity(0.12),
                            Color.clear,
                        ],
                        center: .center,
                        startRadius: 4,
                        endRadius: max(w, h) * 0.56
                    )

                    // Edition frame + procedural sacred symbol
                    // (rotates 180° when reversed while keeping the card nameplate upright for readability)
                    SacredCardCanvas(
                        card: card,
                        edition: edition,
                        primaryTrim: style.primaryTrim,
                        secondaryTrim: style.secondaryTrim,
                        elementColor: Color(rgba: elemTint),
                        compact: compact
                    )
                    .rotationEffect(orientation == .reversed ? .degrees(180) : .zero)

                    VStack(spacing: 0) {
                        let isTinyCard = w < 78
                        let romanBaseSize: CGFloat = isTinyCard ? 9.5 : (compact ? 11.0 : 12.5)
                        let titleBaseSize: CGFloat = isTinyCard ? 10.0 : (compact ? 12.0 : 14.5)
                        let elementBaseSize: CGFloat = 12.0
                        let cardScale = isTinyCard ? 1.0 : CGFloat(fontScale.chromeScaleFactor)
                        let headerDesign: Font.Design = (edition == .lunarMinimal) ? .rounded : .serif

                        // Roman numeral header cartouche (with subtle reversal glyph when reversed)
                        Text(orientation == .reversed ? "\(card.roman) ↺" : card.roman)
                            .font(.system(size: (romanBaseSize * cardScale).rounded(), weight: .semibold, design: headerDesign))
                            .tracking(edition == .lunarMinimal ? 1.6 : 1.1)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .foregroundStyle(
                                orientation == .reversed
                                    ? style.secondaryTrim
                                    : style.primaryTrim
                            )
                            .padding(.top, compact ? 7 : 12)

                        Spacer(minLength: 4)

                        // Upright card title cartouche so card names remain effortlessly legible
                        VStack(spacing: compact ? 1 : 3) {
                            Text(card.name.resolve(locale))
                                .font(.system(size: (titleBaseSize * cardScale).rounded(), weight: .bold, design: headerDesign))
                                .foregroundStyle(Color(rgba: palette.textPrimary))
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)

                            if !compact {
                                Text(card.element.localizedName.resolve(locale))
                                    .font(.system(size: (elementBaseSize * cardScale).rounded(), weight: .medium, design: .rounded))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                    .foregroundStyle(Color(rgba: elemTint))
                            }
                        }
                        .padding(.horizontal, compact ? 6 : 10)
                        .padding(.vertical, compact ? 4 : 6)
                        .background(
                            Capsule(style: .continuous)
                                .fill(style.badgeFill)
                                .overlay(
                                    Capsule(style: .continuous)
                                        .strokeBorder(style.primaryTrim.opacity(0.46), lineWidth: 0.8)
                                )
                        )
                        .padding(.bottom, compact ? 7 : 12)
                    }
                    .frame(width: w, height: h)
                }
            }
        }
        .clipShape(shape)
        .overlay(
            shape.strokeBorder(
                LinearGradient(
                    colors: [
                        style.primaryTrim.opacity(0.88),
                        Color.white.opacity(0.35),
                        Color(rgba: elemTint).opacity(0.68),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: compact ? 1.1 : 1.6
            )
        )
        .shadow(color: Color.black.opacity(0.42), radius: compact ? 8 : 16, x: 0, y: 8)
    }
}

private struct SacredCardCanvas: View {
    let card: TarotCard
    let edition: TarotDeckEdition
    let primaryTrim: Color
    let secondaryTrim: Color
    let elementColor: Color
    let compact: Bool

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            guard w > 16, h > 24 else { return }

            let inset: CGFloat = compact ? 5 : 8
            let outerRect = CGRect(x: inset, y: inset, width: w - inset * 2, height: h - inset * 2)
            let center = CGPoint(x: w * 0.5, y: h * 0.48)
            let radius = min(w, h) * (compact ? 0.25 : 0.27)

            drawEditionFrame(
                context: &context,
                outerRect: outerRect,
                center: center,
                radius: radius
            )

            if card.arcana == .major {
                drawMajorMotif(context: &context, motif: card.motif, center: center, radius: radius)
            } else {
                drawMinorPipConstellation(context: &context, suit: card.suit, number: card.number, center: center, radius: radius)
            }
        }
    }

    private func drawEditionFrame(
        context: inout GraphicsContext,
        outerRect: CGRect,
        center: CGPoint,
        radius: CGFloat
    ) {
        switch edition {
        case .classicWaite:
            let outerPath = Path(roundedRect: outerRect, cornerRadius: compact ? 8 : 12)
            context.stroke(outerPath, with: .color(primaryTrim.opacity(0.45)), lineWidth: 0.95)

            let corners = [
                CGPoint(x: outerRect.minX + 6, y: outerRect.minY + 6),
                CGPoint(x: outerRect.maxX - 6, y: outerRect.minY + 6),
                CGPoint(x: outerRect.minX + 6, y: outerRect.maxY - 6),
                CGPoint(x: outerRect.maxX - 6, y: outerRect.maxY - 6),
            ]
            for pt in corners {
                var diamond = Path()
                let r: CGFloat = compact ? 2.0 : 3.0
                diamond.move(to: CGPoint(x: pt.x, y: pt.y - r))
                diamond.addLine(to: CGPoint(x: pt.x + r, y: pt.y))
                diamond.addLine(to: CGPoint(x: pt.x, y: pt.y + r))
                diamond.addLine(to: CGPoint(x: pt.x - r, y: pt.y))
                diamond.closeSubpath()
                context.fill(diamond, with: .color(primaryTrim.opacity(0.75)))
            }

            let haloRect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
            context.stroke(Path(ellipseIn: haloRect), with: .color(primaryTrim.opacity(0.34)), lineWidth: 0.9)
            let innerHalo = haloRect.insetBy(dx: radius * 0.18, dy: radius * 0.18)
            context.stroke(
                Path(ellipseIn: innerHalo),
                with: .color(elementColor.opacity(0.48)),
                style: StrokeStyle(lineWidth: 0.9, dash: [3, 3])
            )

        case .marseilleCathedral:
            // Stained-glass Gothic cathedral arch + rosette corners
            let outerPath = Path(roundedRect: outerRect, cornerRadius: compact ? 6 : 10)
            context.stroke(outerPath, with: .color(primaryTrim.opacity(0.55)), lineWidth: 1.1)

            var arch = Path()
            let archInset: CGFloat = compact ? 3 : 5
            let archRect = outerRect.insetBy(dx: archInset, dy: archInset)
            let springY = archRect.minY + archRect.width * 0.42
            arch.move(to: CGPoint(x: archRect.minX, y: archRect.maxY))
            arch.addLine(to: CGPoint(x: archRect.minX, y: springY))
            arch.addQuadCurve(
                to: CGPoint(x: archRect.midX, y: archRect.minY + 2),
                control: CGPoint(x: archRect.minX, y: archRect.minY + 6)
            )
            arch.addQuadCurve(
                to: CGPoint(x: archRect.maxX, y: springY),
                control: CGPoint(x: archRect.maxX, y: archRect.minY + 6)
            )
            arch.addLine(to: CGPoint(x: archRect.maxX, y: archRect.maxY))
            arch.closeSubpath()
            context.stroke(arch, with: .color(secondaryTrim.opacity(0.52)), lineWidth: 1.0)

            // 12-spoke stained-glass rose halo behind central motif
            let haloRect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
            context.stroke(Path(ellipseIn: haloRect), with: .color(primaryTrim.opacity(0.48)), lineWidth: 1.05)
            for spoke in 0..<12 {
                let angle = (Double(spoke) / 12.0) * (.pi * 2.0)
                var ray = Path()
                ray.move(to: CGPoint(
                    x: center.x + CGFloat(cos(angle)) * radius * 0.55,
                    y: center.y + CGFloat(sin(angle)) * radius * 0.55
                ))
                ray.addLine(to: CGPoint(
                    x: center.x + CGFloat(cos(angle)) * radius,
                    y: center.y + CGFloat(sin(angle)) * radius
                ))
                context.stroke(ray, with: .color(secondaryTrim.opacity(0.35)), lineWidth: 0.75)
            }

        case .thothAlchemy:
            // Chamfered esoteric octagon border + interlocking alchemical hexagram
            let cut: CGFloat = compact ? 7 : 12
            var oct = Path()
            oct.move(to: CGPoint(x: outerRect.minX + cut, y: outerRect.minY))
            oct.addLine(to: CGPoint(x: outerRect.maxX - cut, y: outerRect.minY))
            oct.addLine(to: CGPoint(x: outerRect.maxX, y: outerRect.minY + cut))
            oct.addLine(to: CGPoint(x: outerRect.maxX, y: outerRect.maxY - cut))
            oct.addLine(to: CGPoint(x: outerRect.maxX - cut, y: outerRect.maxY))
            oct.addLine(to: CGPoint(x: outerRect.minX + cut, y: outerRect.maxY))
            oct.addLine(to: CGPoint(x: outerRect.minX, y: outerRect.maxY - cut))
            oct.addLine(to: CGPoint(x: outerRect.minX, y: outerRect.minY + cut))
            oct.closeSubpath()
            context.stroke(oct, with: .color(primaryTrim.opacity(0.52)), lineWidth: 1.0)

            // Upward & downward interlocking triangles behind motif
            let hexR = radius * 1.04
            for offsetAngle in [-Double.pi / 2.0, Double.pi / 2.0] {
                var tri = Path()
                for v in 0..<3 {
                    let a = offsetAngle + Double(v) * (.pi * 2.0 / 3.0)
                    let pt = CGPoint(
                        x: center.x + CGFloat(cos(a)) * hexR,
                        y: center.y + CGFloat(sin(a)) * hexR
                    )
                    if v == 0 { tri.move(to: pt) } else { tri.addLine(to: pt) }
                }
                tri.closeSubpath()
                let strokeColor = (offsetAngle < 0) ? primaryTrim.opacity(0.36) : secondaryTrim.opacity(0.36)
                context.stroke(tri, with: .color(strokeColor), lineWidth: 0.85)
            }

        case .lunarMinimal:
            // Ultra-clean silver hairline border + delicate lunar axis & crescent orbit
            let hairline = Path(roundedRect: outerRect.insetBy(dx: 1.5, dy: 1.5), cornerRadius: compact ? 8 : 13)
            context.stroke(hairline, with: .color(primaryTrim.opacity(0.32)), lineWidth: 0.75)

            var axis = Path()
            axis.move(to: CGPoint(x: center.x, y: outerRect.minY + (compact ? 16 : 26)))
            axis.addLine(to: CGPoint(x: center.x, y: outerRect.maxY - (compact ? 18 : 30)))
            context.stroke(axis, with: .color(secondaryTrim.opacity(0.22)), lineWidth: 0.7)

            let haloRect = CGRect(x: center.x - radius * 0.94, y: center.y - radius * 0.94, width: radius * 1.88, height: radius * 1.88)
            context.stroke(Path(ellipseIn: haloRect), with: .color(primaryTrim.opacity(0.38)), lineWidth: 0.75)
        }
    }

    private func drawMajorMotif(
        context: inout GraphicsContext,
        motif: SacredMotif,
        center: CGPoint,
        radius: CGFloat
    ) {
        let points: Int
        switch motif {
        case .sunBurst:
            points = 12
        case .wheelOfFate, .eightPointStar:
            points = 8
        case .cosmicWorld, .sacredHeart, .crownChariot:
            points = 6
        case .astralPentacle, .flamingWand:
            points = 5
        case .crescentMoon, .infinityLemniscate, .twinPillars, .sacredChalice, .crossedBlades, .scalesOfJustice, .lanternHermit, .lightningTower:
            points = 4
        }

        drawStarPolygon(
            context: &context,
            center: center,
            outerRadius: radius * 0.88,
            innerRadius: radius * 0.38,
            points: points,
            color: primaryTrim
        )

        switch motif {
        case .infinityLemniscate:
            let lobe = radius * 0.36
            let left = CGRect(x: center.x - lobe * 1.8, y: center.y - lobe * 0.7, width: lobe * 1.8, height: lobe * 1.4)
            let right = CGRect(x: center.x, y: center.y - lobe * 0.7, width: lobe * 1.8, height: lobe * 1.4)
            context.stroke(Path(ellipseIn: left), with: .color(elementColor), lineWidth: 1.5)
            context.stroke(Path(ellipseIn: right), with: .color(elementColor), lineWidth: 1.5)

        case .crescentMoon, .twinPillars, .sacredChalice:
            let moonRect = CGRect(x: center.x - radius * 0.48, y: center.y - radius * 0.48, width: radius * 0.96, height: radius * 0.96)
            context.fill(Path(ellipseIn: moonRect), with: .color(elementColor.opacity(0.32)))

        case .scalesOfJustice, .lanternHermit, .lightningTower, .crossedBlades:
            var tri = Path()
            tri.move(to: CGPoint(x: center.x, y: center.y - radius * 0.72))
            tri.addLine(to: CGPoint(x: center.x + radius * 0.64, y: center.y + radius * 0.48))
            tri.addLine(to: CGPoint(x: center.x - radius * 0.64, y: center.y + radius * 0.48))
            tri.closeSubpath()
            context.stroke(tri, with: .color(elementColor.opacity(0.85)), lineWidth: 1.3)

        case .sunBurst, .eightPointStar, .wheelOfFate, .astralPentacle, .flamingWand, .cosmicWorld, .sacredHeart, .crownChariot:
            let core = CGRect(x: center.x - radius * 0.22, y: center.y - radius * 0.22, width: radius * 0.44, height: radius * 0.44)
            context.fill(Path(ellipseIn: core), with: .color(elementColor.opacity(0.65)))
        }
    }

    private func drawMinorPipConstellation(
        context: inout GraphicsContext,
        suit: TarotSuit,
        number: Int,
        center: CGPoint,
        radius: CGFloat
    ) {
        if number >= 11 {
            var crown = Path()
            let cw = radius * 0.85
            let ch = radius * 0.42
            let baseY = center.y - radius * 0.35
            crown.move(to: CGPoint(x: center.x - cw * 0.5, y: baseY + ch))
            crown.addLine(to: CGPoint(x: center.x - cw * 0.5, y: baseY))
            crown.addLine(to: CGPoint(x: center.x - cw * 0.2, y: baseY + ch * 0.48))
            crown.addLine(to: CGPoint(x: center.x, y: baseY - ch * 0.2))
            crown.addLine(to: CGPoint(x: center.x + cw * 0.2, y: baseY + ch * 0.48))
            crown.addLine(to: CGPoint(x: center.x + cw * 0.5, y: baseY))
            crown.addLine(to: CGPoint(x: center.x + cw * 0.5, y: baseY + ch))
            crown.closeSubpath()
            context.stroke(crown, with: .color(primaryTrim), lineWidth: 1.3)
            drawSuitGlyph(context: &context, suit: suit, at: CGPoint(x: center.x, y: center.y + radius * 0.32), size: radius * 0.44)
            return
        }

        let count = max(1, min(10, number))
        if count == 1 {
            drawSuitGlyph(context: &context, suit: suit, at: center, size: radius * 0.72)
            return
        }

        let ringRadius = radius * 0.64
        for idx in 0..<count {
            let angle = (Double(idx) / Double(count)) * (.pi * 2.0) - (.pi / 2.0)
            let pt = CGPoint(
                x: center.x + CGFloat(cos(angle)) * ringRadius,
                y: center.y + CGFloat(sin(angle)) * ringRadius
            )
            drawSuitGlyph(context: &context, suit: suit, at: pt, size: radius * (count > 6 ? 0.22 : 0.27))
        }
    }

    private func drawSuitGlyph(
        context: inout GraphicsContext,
        suit: TarotSuit,
        at point: CGPoint,
        size: CGFloat
    ) {
        switch suit {
        case .wands, .major:
            var diamond = Path()
            diamond.move(to: CGPoint(x: point.x, y: point.y - size))
            diamond.addLine(to: CGPoint(x: point.x + size * 0.52, y: point.y))
            diamond.addLine(to: CGPoint(x: point.x, y: point.y + size))
            diamond.addLine(to: CGPoint(x: point.x - size * 0.52, y: point.y))
            diamond.closeSubpath()
            context.fill(diamond, with: .color(elementColor.opacity(0.75)))
            context.stroke(diamond, with: .color(primaryTrim), lineWidth: 1.0)

        case .cups:
            var cup = Path()
            cup.addArc(
                center: CGPoint(x: point.x, y: point.y - size * 0.2),
                radius: size * 0.65,
                startAngle: .degrees(0),
                endAngle: .degrees(180),
                clockwise: false
            )
            cup.closeSubpath()
            context.fill(cup, with: .color(elementColor.opacity(0.72)))
            var stem = Path()
            stem.move(to: CGPoint(x: point.x, y: point.y + size * 0.45))
            stem.addLine(to: CGPoint(x: point.x, y: point.y + size * 0.9))
            stem.move(to: CGPoint(x: point.x - size * 0.4, y: point.y + size * 0.9))
            stem.addLine(to: CGPoint(x: point.x + size * 0.4, y: point.y + size * 0.9))
            context.stroke(stem, with: .color(primaryTrim), lineWidth: 1.1)

        case .swords:
            var blade = Path()
            blade.move(to: CGPoint(x: point.x, y: point.y - size))
            blade.addLine(to: CGPoint(x: point.x, y: point.y + size))
            blade.move(to: CGPoint(x: point.x - size * 0.55, y: point.y - size * 0.25))
            blade.addLine(to: CGPoint(x: point.x + size * 0.55, y: point.y - size * 0.25))
            context.stroke(blade, with: .color(elementColor), lineWidth: 1.35)

        case .pentacles:
            let circle = CGRect(x: point.x - size * 0.72, y: point.y - size * 0.72, width: size * 1.44, height: size * 1.44)
            context.stroke(Path(ellipseIn: circle), with: .color(primaryTrim), lineWidth: 1.0)
            drawStarPolygon(
                context: &context,
                center: point,
                outerRadius: size * 0.66,
                innerRadius: size * 0.28,
                points: 5,
                color: elementColor
            )
        }
    }

    private func drawStarPolygon(
        context: inout GraphicsContext,
        center: CGPoint,
        outerRadius: CGFloat,
        innerRadius: CGFloat,
        points: Int,
        color: Color
    ) {
        guard points >= 3 else { return }
        var path = Path()
        let totalVertices = points * 2
        for idx in 0..<totalVertices {
            let r = (idx % 2 == 0) ? outerRadius : innerRadius
            let angle = (Double(idx) / Double(totalVertices)) * (.pi * 2.0) - (.pi / 2.0)
            let pt = CGPoint(
                x: center.x + CGFloat(cos(angle)) * r,
                y: center.y + CGFloat(sin(angle)) * r
            )
            if idx == 0 {
                path.move(to: pt)
            } else {
                path.addLine(to: pt)
            }
        }
        path.closeSubpath()
        context.fill(path, with: .color(color.opacity(0.22)))
        context.stroke(path, with: .color(color.opacity(0.88)), lineWidth: 1.15)
    }
}

/// Edition-aware Tarot card back rendered across the shuffling deck, 78-card spread table, and deck edition switcher.
public struct TarotCardBackView: View {
    public let compact: Bool
    public let isHighlighted: Bool
    public let editionOverride: TarotDeckEdition?

    @Environment(\.tarotPalette) private var palette
    @Environment(\.tarotDeckEdition) private var envDeckEdition

    public init(
        compact: Bool = false,
        isHighlighted: Bool = false,
        edition: TarotDeckEdition? = nil
    ) {
        self.compact = compact
        self.isHighlighted = isHighlighted
        self.editionOverride = edition
    }

    public var body: some View {
        let edition = editionOverride ?? envDeckEdition
        let style = DeckEditionVisualStyle.resolve(edition: edition, palette: palette)
        let shape = RoundedRectangle(cornerRadius: compact ? 10 : TarotRadius.card, style: .continuous)

        ZStack {
            shape.fill(
                LinearGradient(
                    colors: [
                        style.substrateTop,
                        style.substrateBottom,
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            Canvas { context, size in
                let w = size.width
                let h = size.height
                guard w > 12, h > 18 else { return }

                let inset: CGFloat = compact ? 4 : 7
                let frameRect = CGRect(x: inset, y: inset, width: w - inset * 2, height: h - inset * 2)
                let center = CGPoint(x: w * 0.5, y: h * 0.5)
                let r = min(w, h) * 0.30

                switch edition {
                case .classicWaite:
                    context.stroke(
                        Path(roundedRect: frameRect, cornerRadius: compact ? 6 : 11),
                        with: .color(style.primaryTrim.opacity(0.58)),
                        lineWidth: 1.0
                    )

                    let ring = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
                    context.stroke(Path(ellipseIn: ring), with: .color(style.primaryTrim.opacity(0.68)), lineWidth: 1.1)

                    let outerRing = ring.insetBy(dx: -r * 0.25, dy: -r * 0.25)
                    context.stroke(
                        Path(ellipseIn: outerRing),
                        with: .color(style.secondaryTrim.opacity(0.42)),
                        style: StrokeStyle(lineWidth: 0.8, dash: [2.5, 2.5])
                    )

                    // 8-point astrolabe compass
                    var star = Path()
                    for idx in 0..<16 {
                        let rad = (idx % 2 == 0) ? r * 0.92 : r * 0.30
                        let angle = (Double(idx) / 16.0) * (.pi * 2.0)
                        let pt = CGPoint(
                            x: center.x + CGFloat(cos(angle)) * rad,
                            y: center.y + CGFloat(sin(angle)) * rad
                        )
                        if idx == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
                    }
                    star.closeSubpath()
                    context.fill(star, with: .color(style.primaryTrim.opacity(0.24)))
                    context.stroke(star, with: .color(style.primaryTrim.opacity(0.86)), lineWidth: 0.95)

                case .marseilleCathedral:
                    // Stained-glass diamond lattice + 12-petal cathedral rose window
                    context.stroke(
                        Path(roundedRect: frameRect, cornerRadius: compact ? 5 : 9),
                        with: .color(style.primaryTrim.opacity(0.70)),
                        lineWidth: 1.15
                    )

                    let step = max(10.0, min(w, h) * 0.24)
                    var lattice = Path()
                    var offset: CGFloat = -h
                    while offset < w + h {
                        lattice.move(to: CGPoint(x: max(frameRect.minX, frameRect.minX + offset), y: max(frameRect.minY, frameRect.minY - offset)))
                        lattice.addLine(to: CGPoint(x: min(frameRect.maxX, frameRect.minX + offset + h), y: min(frameRect.maxY, frameRect.minY - offset + h)))
                        offset += step
                    }
                    context.stroke(lattice, with: .color(style.primaryTrim.opacity(0.16)), lineWidth: 0.65)

                    let outerRose = CGRect(x: center.x - r * 1.08, y: center.y - r * 1.08, width: r * 2.16, height: r * 2.16)
                    context.fill(Path(ellipseIn: outerRose), with: .color(style.secondaryTrim.opacity(0.22)))
                    context.stroke(Path(ellipseIn: outerRose), with: .color(style.primaryTrim.opacity(0.82)), lineWidth: 1.1)

                    for idx in 0..<12 {
                        let angle = (Double(idx) / 12.0) * (.pi * 2.0)
                        let petalCenter = CGPoint(
                            x: center.x + CGFloat(cos(angle)) * r * 0.56,
                            y: center.y + CGFloat(sin(angle)) * r * 0.56
                        )
                        let pr = r * 0.34
                        let petalRect = CGRect(x: petalCenter.x - pr, y: petalCenter.y - pr, width: pr * 2, height: pr * 2)
                        context.stroke(Path(ellipseIn: petalRect), with: .color(style.primaryTrim.opacity(0.55)), lineWidth: 0.75)
                    }

                    let coreRect = CGRect(x: center.x - r * 0.26, y: center.y - r * 0.26, width: r * 0.52, height: r * 0.52)
                    context.fill(Path(ellipseIn: coreRect), with: .color(style.primaryTrim.opacity(0.80)))

                case .thothAlchemy:
                    // Esoteric prism rays + chamfered frame + Rosicrucian interlocking hexagram
                    let cut: CGFloat = compact ? 5 : 9
                    var oct = Path()
                    oct.move(to: CGPoint(x: frameRect.minX + cut, y: frameRect.minY))
                    oct.addLine(to: CGPoint(x: frameRect.maxX - cut, y: frameRect.minY))
                    oct.addLine(to: CGPoint(x: frameRect.maxX, y: frameRect.minY + cut))
                    oct.addLine(to: CGPoint(x: frameRect.maxX, y: frameRect.maxY - cut))
                    oct.addLine(to: CGPoint(x: frameRect.maxX - cut, y: frameRect.maxY))
                    oct.addLine(to: CGPoint(x: frameRect.minX + cut, y: frameRect.maxY))
                    oct.addLine(to: CGPoint(x: frameRect.minX, y: frameRect.maxY - cut))
                    oct.addLine(to: CGPoint(x: frameRect.minX, y: frameRect.minY + cut))
                    oct.closeSubpath()
                    context.stroke(oct, with: .color(style.primaryTrim.opacity(0.62)), lineWidth: 1.0)

                    // Diagonal prism cross-rays
                    var rays = Path()
                    rays.move(to: CGPoint(x: frameRect.minX + cut, y: frameRect.minY + cut))
                    rays.addLine(to: CGPoint(x: frameRect.maxX - cut, y: frameRect.maxY - cut))
                    rays.move(to: CGPoint(x: frameRect.maxX - cut, y: frameRect.minY + cut))
                    rays.addLine(to: CGPoint(x: frameRect.minX + cut, y: frameRect.maxY - cut))
                    context.stroke(rays, with: .color(style.secondaryTrim.opacity(0.28)), lineWidth: 0.75)

                    // Interlocking upward (cyan) & downward (magenta) triangles
                    let hexR = r * 1.05
                    for (idx, startAngle) in [-Double.pi / 2.0, Double.pi / 2.0].enumerated() {
                        var tri = Path()
                        for v in 0..<3 {
                            let a = startAngle + Double(v) * (.pi * 2.0 / 3.0)
                            let pt = CGPoint(
                                x: center.x + CGFloat(cos(a)) * hexR,
                                y: center.y + CGFloat(sin(a)) * hexR
                            )
                            if v == 0 { tri.move(to: pt) } else { tri.addLine(to: pt) }
                        }
                        tri.closeSubpath()
                        let c = (idx == 0) ? style.primaryTrim : style.secondaryTrim
                        context.fill(tri, with: .color(c.opacity(0.14)))
                        context.stroke(tri, with: .color(c.opacity(0.86)), lineWidth: 1.0)
                    }

                    let prismCore = CGRect(x: center.x - r * 0.22, y: center.y - r * 0.22, width: r * 0.44, height: r * 0.44)
                    context.fill(Path(ellipseIn: prismCore), with: .color(Color.white.opacity(0.75)))

                case .lunarMinimal:
                    // Serene minimalist silver hairline + vertical triple-moon phase axis
                    context.stroke(
                        Path(roundedRect: frameRect, cornerRadius: compact ? 6 : 11),
                        with: .color(style.primaryTrim.opacity(0.38)),
                        lineWidth: 0.8
                    )

                    var axis = Path()
                    axis.move(to: CGPoint(x: center.x, y: frameRect.minY + frameRect.height * 0.14))
                    axis.addLine(to: CGPoint(x: center.x, y: frameRect.maxY - frameRect.height * 0.14))
                    context.stroke(axis, with: .color(style.secondaryTrim.opacity(0.35)), lineWidth: 0.75)

                    // Central silver eclipse ring
                    let fullMoon = CGRect(x: center.x - r * 0.72, y: center.y - r * 0.72, width: r * 1.44, height: r * 1.44)
                    context.fill(Path(ellipseIn: fullMoon), with: .color(style.primaryTrim.opacity(0.16)))
                    context.stroke(Path(ellipseIn: fullMoon), with: .color(style.primaryTrim.opacity(0.88)), lineWidth: 1.0)

                    // Top & bottom miniature moon phase orbs
                    let miniR = r * 0.32
                    let topOrb = CGRect(x: center.x - miniR, y: center.y - r * 1.38 - miniR, width: miniR * 2, height: miniR * 2)
                    let botOrb = CGRect(x: center.x - miniR, y: center.y + r * 1.38 - miniR, width: miniR * 2, height: miniR * 2)
                    context.stroke(Path(ellipseIn: topOrb), with: .color(style.secondaryTrim.opacity(0.72)), lineWidth: 0.85)
                    context.stroke(Path(ellipseIn: botOrb), with: .color(style.secondaryTrim.opacity(0.72)), lineWidth: 0.85)
                }
            }
        }
        .clipShape(shape)
        .overlay(
            shape.strokeBorder(
                style.primaryTrim.opacity(isHighlighted ? 0.98 : 0.56),
                lineWidth: isHighlighted ? 2.0 : 1.15
            )
        )
        .shadow(
            color: (isHighlighted ? style.primaryTrim : Color.black).opacity(isHighlighted ? 0.46 : 0.35),
            radius: isHighlighted ? 14 : 8,
            x: 0,
            y: 6
        )
    }
}

/// Frame-accurate two-sided 3D Y-axis perspective card flip (`0°` = face-down back, `180°` = face-up unmirrored front).
/// Implements `Animatable` so SwiftUI evaluates the `90°` edge-on face swap at the exact geometric midpoint without mirroring.
public struct TarotTwoSided3DCardFlipView<Back: View, Front: View>: View, Animatable {
    public var flipDegrees: Double
    public let perspective: CGFloat
    public let cornerRadius: CGFloat
    public let sheenTint: Color
    private let backContent: Back
    private let frontContent: Front

    public nonisolated var animatableData: Double {
        get { flipDegrees }
        set { flipDegrees = newValue }
    }

    public init(
        flipDegrees: Double,
        perspective: CGFloat = 0.52,
        cornerRadius: CGFloat = TarotRadius.card,
        sheenTint: Color = .white,
        @ViewBuilder back: () -> Back,
        @ViewBuilder front: () -> Front
    ) {
        self.flipDegrees = flipDegrees
        self.perspective = perspective
        self.cornerRadius = cornerRadius
        self.sheenTint = sheenTint
        self.backContent = back()
        self.frontContent = front()
    }

    public var body: some View {
        let clamped = min(180.0, max(0.0, flipDegrees))
        let edgeProximity = max(0.0, 1.0 - abs(clamped - 90.0) / 90.0)

        ZStack {
            if clamped < 90.0 {
                backContent
                    .overlay {
                        specularSheenOverlay(edgeProximity: edgeProximity, isFrontHalf: false)
                    }
                    .rotation3DEffect(
                        .degrees(clamped),
                        axis: (x: 0, y: 1, z: 0),
                        perspective: perspective
                    )
            } else {
                frontContent
                    .overlay {
                        specularSheenOverlay(edgeProximity: edgeProximity, isFrontHalf: true)
                    }
                    .rotation3DEffect(
                        .degrees(clamped - 180.0),
                        axis: (x: 0, y: 1, z: 0),
                        perspective: perspective
                    )
            }
        }
    }

    @ViewBuilder
    private func specularSheenOverlay(edgeProximity: Double, isFrontHalf: Bool) -> some View {
        if edgeProximity > 0.02 {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            sheenTint.opacity(isFrontHalf ? 0.34 * edgeProximity : 0.08 * edgeProximity),
                            Color.white.opacity(0.28 * edgeProximity),
                            sheenTint.opacity(isFrontHalf ? 0.06 * edgeProximity : 0.30 * edgeProximity),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .allowsHitTesting(false)
        }
    }
}

/// Interactive 3D perspective flippable Tarot card transitioning smoothly from celestial back to sacred face,
/// with an optional gacha-style elemental shimmer burst when freshly flipped.
public struct TarotFlippableCardView: View {
    public let card: TarotCard
    public let orientation: CardOrientation
    public let isRevealed: Bool
    public let locale: TarotLocale
    public let compact: Bool
    public let isFreshlyFlipped: Bool
    public let animateFlipOnAppear: Bool
    public let editionOverride: TarotDeckEdition?

    @Environment(\.tarotPalette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var flipDegrees: Double
    @State private var burstProgress: CGFloat = 0

    public init(
        card: TarotCard,
        orientation: CardOrientation,
        isRevealed: Bool,
        locale: TarotLocale,
        compact: Bool = false,
        isFreshlyFlipped: Bool = false,
        animateFlipOnAppear: Bool = false,
        edition: TarotDeckEdition? = nil
    ) {
        self.card = card
        self.orientation = orientation
        self.isRevealed = isRevealed
        self.locale = locale
        self.compact = compact
        self.isFreshlyFlipped = isFreshlyFlipped
        self.animateFlipOnAppear = animateFlipOnAppear
        self.editionOverride = edition
        if isRevealed && !animateFlipOnAppear {
            self._flipDegrees = State(initialValue: 180.0)
        } else {
            self._flipDegrees = State(initialValue: 0.0)
        }
    }

    public var body: some View {
        let elemColor = Color(rgba: palette.elementTint(for: card.element))
        let goldColor = Color(rgba: palette.accentGold)
        let cardCornerRadius: CGFloat = compact ? 12 : TarotRadius.card

        ZStack {
            if reduceMotion {
                if isRevealed {
                    ProceduralTarotCardFaceView(
                        card: card,
                        orientation: orientation,
                        locale: locale,
                        compact: compact,
                        edition: editionOverride
                    )
                } else {
                    TarotCardBackView(
                        compact: compact,
                        isHighlighted: true,
                        edition: editionOverride
                    )
                }
            } else {
                TarotTwoSided3DCardFlipView(
                    flipDegrees: flipDegrees,
                    perspective: 0.54,
                    cornerRadius: cardCornerRadius,
                    sheenTint: goldColor
                ) {
                    TarotCardBackView(
                        compact: compact,
                        isHighlighted: true,
                        edition: editionOverride
                    )
                } front: {
                    ProceduralTarotCardFaceView(
                        card: card,
                        orientation: orientation,
                        locale: locale,
                        compact: compact,
                        edition: editionOverride
                    )
                }
            }

            if isRevealed && isFreshlyFlipped && burstProgress < 1.0 {
                RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [goldColor, elemColor, Color.white],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: max(0.5, (1.0 - burstProgress) * 3.2)
                    )
                    .scaleEffect(1.0 + burstProgress * 0.14)
                    .opacity(Double(1.0 - burstProgress))
                    .allowsHitTesting(false)
            }
        }
        .aspectRatio(TarotMetrics.cardAspectRatio, contentMode: .fit)
        .scaleEffect(isRevealed && isFreshlyFlipped && burstProgress < 0.5 ? 1.04 : 1.0)
        .onAppear {
            if isRevealed {
                if animateFlipOnAppear && !reduceMotion {
                    flipDegrees = 0.0
                    withAnimation(.spring(response: 0.56, dampingFraction: 0.78)) {
                        flipDegrees = 180.0
                    }
                } else {
                    flipDegrees = 180.0
                }
                if isFreshlyFlipped {
                    triggerFiniteRevealBurst()
                }
            } else {
                flipDegrees = 0.0
            }
        }
        .onChange(of: isRevealed) { _, newValue in
            let target = newValue ? 180.0 : 0.0
            if reduceMotion {
                flipDegrees = target
            } else {
                withAnimation(.spring(response: 0.56, dampingFraction: 0.78)) {
                    flipDegrees = target
                }
            }
            if newValue {
                triggerFiniteRevealBurst()
            }
        }
        .onChange(of: isFreshlyFlipped) { _, newValue in
            if newValue && isRevealed {
                triggerFiniteRevealBurst()
            }
        }
    }

    private func triggerFiniteRevealBurst() {
        if reduceMotion {
            burstProgress = 1.0
            return
        }
        burstProgress = 0.0
        withAnimation(.easeOut(duration: 0.68)) {
            burstProgress = 1.0
        }
    }
}

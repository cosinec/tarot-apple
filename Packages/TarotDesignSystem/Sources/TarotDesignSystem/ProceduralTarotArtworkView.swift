import SwiftUI
import TarotCore
import TarotDesignTokens
import TarotKit

/// Procedural sacred geometry face artwork for all 78 Rider-Waite-Smith Tarot cards.
public struct ProceduralTarotCardFaceView: View {
    public let card: TarotCard
    public let orientation: CardOrientation
    public let locale: TarotLocale
    public let compact: Bool

    @Environment(\.tarotPalette) private var palette
    @Environment(\.tarotFontScale) private var fontScale

    public init(
        card: TarotCard,
        orientation: CardOrientation = .upright,
        locale: TarotLocale = .zhCN,
        compact: Bool = false
    ) {
        self.card = card
        self.orientation = orientation
        self.locale = locale
        self.compact = compact
    }

    public var body: some View {
        let elemTint = palette.elementTint(for: card.element)
        let shape = RoundedRectangle(cornerRadius: compact ? 12 : TarotRadius.card, style: .continuous)

        ZStack {
            // Deep velvet card substrate with elemental radial aura
            shape.fill(
                LinearGradient(
                    colors: [
                        Color(rgba: palette.canvasMid),
                        Color(rgba: palette.canvasBottom),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )

            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack {
                    RadialGradient(
                        colors: [
                            Color(rgba: elemTint).opacity(0.30),
                            Color(rgba: palette.accentGold).opacity(0.08),
                            Color.clear,
                        ],
                        center: .center,
                        startRadius: 4,
                        endRadius: max(w, h) * 0.56
                    )

                    // Double Art-Nouveau golden filigree frame + procedural sacred symbol
                    // (rotates 180° when reversed while keeping the card nameplate upright for readability)
                    SacredCardCanvas(
                        card: card,
                        gold: Color(rgba: palette.accentGold),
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

                        // Roman numeral header cartouche (with subtle reversal glyph when reversed)
                        Text(orientation == .reversed ? "\(card.roman) ↺" : card.roman)
                            .font(.system(size: (romanBaseSize * cardScale).rounded(), weight: .semibold, design: .serif))
                            .tracking(1.1)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .foregroundStyle(
                                orientation == .reversed
                                    ? Color(rgba: palette.accentSecondary)
                                    : Color(rgba: palette.accentGold)
                            )
                            .padding(.top, compact ? 7 : 12)

                        Spacer(minLength: 4)

                        // Upright card title cartouche so card names remain effortlessly legible
                        VStack(spacing: compact ? 1 : 3) {
                            Text(card.name.resolve(locale))
                                .font(.system(size: (titleBaseSize * cardScale).rounded(), weight: .bold, design: .serif))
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
                                .fill(Color(rgba: palette.canvasBottom).opacity(0.82))
                                .overlay(
                                    Capsule(style: .continuous)
                                        .strokeBorder(Color(rgba: palette.accentGold).opacity(0.42), lineWidth: 0.8)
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
                        Color(rgba: palette.accentGold).opacity(0.85),
                        Color.white.opacity(0.35),
                        Color(rgba: elemTint).opacity(0.65),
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
    let gold: Color
    let elementColor: Color
    let compact: Bool

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            guard w > 16, h > 24 else { return }

            let inset: CGFloat = compact ? 5 : 8
            let outerRect = CGRect(x: inset, y: inset, width: w - inset * 2, height: h - inset * 2)
            let outerPath = Path(roundedRect: outerRect, cornerRadius: compact ? 8 : 12)
            context.stroke(outerPath, with: .color(gold.opacity(0.42)), lineWidth: 0.9)

            // Corner celestial diamonds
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
                context.fill(diamond, with: .color(gold.opacity(0.7)))
            }

            let center = CGPoint(x: w * 0.5, y: h * 0.48)
            let radius = min(w, h) * (compact ? 0.25 : 0.27)

            // Halo rings
            let haloRect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
            context.stroke(Path(ellipseIn: haloRect), with: .color(gold.opacity(0.32)), lineWidth: 0.9)

            let innerHalo = haloRect.insetBy(dx: radius * 0.18, dy: radius * 0.18)
            context.stroke(
                Path(ellipseIn: innerHalo),
                with: .color(elementColor.opacity(0.48)),
                style: StrokeStyle(lineWidth: 0.9, dash: [3, 3])
            )

            if card.arcana == .major {
                drawMajorMotif(context: &context, motif: card.motif, center: center, radius: radius)
            } else {
                drawMinorPipConstellation(context: &context, suit: card.suit, number: card.number, center: center, radius: radius)
            }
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
            color: gold
        )

        // Secondary sacred geometry overlay tailored by motif group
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
            // Court card royal crown + central suit emblem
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
            context.stroke(crown, with: .color(gold), lineWidth: 1.3)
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
            context.stroke(diamond, with: .color(gold), lineWidth: 1.0)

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
            context.stroke(stem, with: .color(gold), lineWidth: 1.1)

        case .swords:
            var blade = Path()
            blade.move(to: CGPoint(x: point.x, y: point.y - size))
            blade.addLine(to: CGPoint(x: point.x, y: point.y + size))
            blade.move(to: CGPoint(x: point.x - size * 0.55, y: point.y - size * 0.25))
            blade.addLine(to: CGPoint(x: point.x + size * 0.55, y: point.y - size * 0.25))
            context.stroke(blade, with: .color(elementColor), lineWidth: 1.35)

        case .pentacles:
            let circle = CGRect(x: point.x - size * 0.72, y: point.y - size * 0.72, width: size * 1.44, height: size * 1.44)
            context.stroke(Path(ellipseIn: circle), with: .color(gold), lineWidth: 1.0)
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

/// Ornate celestial astrolabe card back used during shuffling, arc fan selection, and pre-reveal slots.
public struct TarotCardBackView: View {
    public let compact: Bool
    public let isHighlighted: Bool

    @Environment(\.tarotPalette) private var palette

    public init(compact: Bool = false, isHighlighted: Bool = false) {
        self.compact = compact
        self.isHighlighted = isHighlighted
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: compact ? 10 : TarotRadius.card, style: .continuous)

        ZStack {
            shape.fill(
                LinearGradient(
                    colors: [
                        Color(rgba: palette.canvasTop),
                        Color(rgba: palette.canvasMid),
                        Color(rgba: palette.canvasBottom),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            Canvas { context, size in
                let w = size.width
                let h = size.height
                guard w > 12, h > 18 else { return }
                let gold = Color(rgba: palette.accentGold)
                let secondary = Color(rgba: palette.accentSecondary)

                let inset: CGFloat = compact ? 4 : 7
                let frameRect = CGRect(x: inset, y: inset, width: w - inset * 2, height: h - inset * 2)
                context.stroke(
                    Path(roundedRect: frameRect, cornerRadius: compact ? 6 : 11),
                    with: .color(gold.opacity(0.55)),
                    lineWidth: 1.0
                )

                let center = CGPoint(x: w * 0.5, y: h * 0.5)
                let r = min(w, h) * 0.30
                let ring = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
                context.stroke(Path(ellipseIn: ring), with: .color(gold.opacity(0.65)), lineWidth: 1.1)

                let outerRing = ring.insetBy(dx: -r * 0.25, dy: -r * 0.25)
                context.stroke(
                    Path(ellipseIn: outerRing),
                    with: .color(secondary.opacity(0.40)),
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
                context.fill(star, with: .color(gold.opacity(0.24)))
                context.stroke(star, with: .color(gold.opacity(0.85)), lineWidth: 0.95)
            }
        }
        .clipShape(shape)
        .overlay(
            shape.strokeBorder(
                Color(rgba: palette.accentGold).opacity(isHighlighted ? 0.98 : 0.58),
                lineWidth: isHighlighted ? 2.0 : 1.15
            )
        )
        .shadow(
            color: (isHighlighted ? Color(rgba: palette.accentGold) : Color.black).opacity(isHighlighted ? 0.46 : 0.35),
            radius: isHighlighted ? 14 : 8,
            x: 0,
            y: 6
        )
    }
}

/// Interactive 3D perspective flippable Tarot card transitioning smoothly from celestial back to sacred face.
public struct TarotFlippableCardView: View {
    public let card: TarotCard
    public let orientation: CardOrientation
    public let isRevealed: Bool
    public let locale: TarotLocale
    public let compact: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        card: TarotCard,
        orientation: CardOrientation,
        isRevealed: Bool,
        locale: TarotLocale,
        compact: Bool = false
    ) {
        self.card = card
        self.orientation = orientation
        self.isRevealed = isRevealed
        self.locale = locale
        self.compact = compact
    }

    public var body: some View {
        ZStack {
            if isRevealed {
                ProceduralTarotCardFaceView(
                    card: card,
                    orientation: orientation,
                    locale: locale,
                    compact: compact
                )
            } else {
                TarotCardBackView(compact: compact, isHighlighted: true)
            }
        }
        .aspectRatio(TarotMetrics.cardAspectRatio, contentMode: .fit)
        .rotation3DEffect(
            .degrees(reduceMotion ? 0 : (isRevealed ? 0 : 180)),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.65
        )
        .animation(
            reduceMotion ? .easeInOut(duration: 0.18) : .spring(response: 0.52, dampingFraction: 0.78),
            value: isRevealed
        )
    }
}

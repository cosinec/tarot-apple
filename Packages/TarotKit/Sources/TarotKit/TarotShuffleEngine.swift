import Foundation

public protocol TarotRandomSource: Sendable {
    mutating func nextUInt64() -> UInt64
}

public struct SystemTarotRandomSource: TarotRandomSource {
    public init() {}

    public mutating func nextUInt64() -> UInt64 {
        var rng = SystemRandomNumberGenerator()
        return rng.next()
    }
}

/// Deterministic SplitMix64 generator for seeded daily draws and reproducible unit tests.
public struct SeededSplitMix64RandomSource: TarotRandomSource {
    private var state: UInt64

    public init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    public mutating func nextUInt64() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

public enum TarotShuffleEngine {
    /// Unbiased Fisher-Yates shuffle over any Tarot card array.
    public static func shuffle<R: TarotRandomSource>(
        _ cards: [TarotCard],
        using rng: inout R
    ) -> [TarotCard] {
        guard cards.count > 1 else { return cards }
        var copy = cards
        for idx in stride(from: copy.count - 1, through: 1, by: -1) {
            let bound = UInt64(idx + 1)
            let swapIndex = Int(rng.nextUInt64() % bound)
            if swapIndex != idx {
                copy.swapAt(idx, swapIndex)
            }
        }
        return copy
    }

    /// Simulates physical deck cutting at a normalized ratio (`0.1 ... 0.9`).
    public static func cut(
        _ cards: [TarotCard],
        ratio: Double
    ) -> [TarotCard] {
        guard cards.count > 2 else { return cards }
        let clamped = min(0.9, max(0.1, ratio))
        let splitIndex = max(1, min(cards.count - 1, Int((Double(cards.count) * clamped).rounded())))
        let topHalf = Array(cards[..<splitIndex])
        let bottomHalf = Array(cards[splitIndex...])
        return bottomHalf + topHalf
    }

    /// Draws `count` cards from specified fan indices (or top of shuffled deck) with reversal evaluation.
    public static func draw<R: TarotRandomSource>(
        from deck: [TarotCard],
        selectedDeckIndices: [Int],
        allowReversals: Bool,
        reversalProbability: Double = 0.36,
        now: Date = Date(),
        using rng: inout R
    ) -> [DrawnCard] {
        guard !deck.isEmpty else { return [] }
        let clampedProb = min(1.0, max(0.0, reversalProbability))
        var usedIndices = Set<Int>()
        var result: [DrawnCard] = []

        for (slotIndex, requestedIdx) in selectedDeckIndices.enumerated() {
            var resolved = ((requestedIdx % deck.count) + deck.count) % deck.count
            while usedIndices.contains(resolved) && usedIndices.count < deck.count {
                resolved = (resolved + 1) % deck.count
            }
            usedIndices.insert(resolved)
            let card = deck[resolved]
            let orientation: CardOrientation
            if allowReversals {
                let roll = Double(rng.nextUInt64() % 10_000) / 10_000.0
                orientation = roll < clampedProb ? .reversed : .upright
            } else {
                orientation = .upright
            }
            result.append(
                DrawnCard(
                    positionIndex: slotIndex,
                    cardId: card.id,
                    orientation: orientation,
                    isRevealed: false,
                    drawnAt: now
                )
            )
        }
        return result
    }

    /// Stable YYYY-MM-DD day key and 64-bit seed for Daily Tarot guidance.
    public static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        let y = comps.year ?? 2026
        let m = comps.month ?? 1
        let d = comps.day ?? 1
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    public static func dailySeed(for date: Date, calendar: Calendar = .current) -> UInt64 {
        let key = dayKey(for: date, calendar: calendar)
        var hash: UInt64 = 14695981039346656037
        for byte in key.utf8 {
            hash ^= UInt64(byte)
            hash &*= 1099511628211
        }
        return hash
    }
}

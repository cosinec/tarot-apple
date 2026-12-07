import Foundation
import TarotKit

/// Canonical 78-card Rider-Waite-Smith trilingual catalog (22 Major Arcana + 56 Minor Arcana).
public enum TarotDeckCatalog {
    public static let allCards: [TarotCard] = {
        let majors = MajorArcanaData.buildAll()
        let minors = MinorArcanaData.buildAll()
        return majors + minors
    }()

    public static let cardsById: [String: TarotCard] = {
        Dictionary(
            allCards.map { ($0.id, $0) },
            uniquingKeysWith: { _, latest in latest }
        )
    }()

    public static let majorArcanaByNumber: [Int: TarotCard] = {
        let majors = allCards.filter { $0.arcana == .major }
        return Dictionary(
            majors.map { ($0.number, $0) },
            uniquingKeysWith: { _, latest in latest }
        )
    }()

    public static func card(id: String) -> TarotCard? {
        cardsById[id]
    }

    public static func majorCard(number: Int) -> TarotCard? {
        majorArcanaByNumber[number]
    }

    public static func filterCards(
        suit: TarotSuit? = nil,
        searchQuery: String = "",
        locale: TarotLocale = .zhCN
    ) -> [TarotCard] {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return allCards.filter { card in
            if let suit, card.suit != suit {
                return false
            }
            guard !trimmed.isEmpty else { return true }
            if card.name.resolve(locale).lowercased().contains(trimmed) { return true }
            if card.name.en.lowercased().contains(trimmed) { return true }
            if card.roman.lowercased().contains(trimmed) { return true }
            let upMatch = card.uprightKeywords.resolve(locale).contains { $0.lowercased().contains(trimmed) }
            if upMatch { return true }
            let revMatch = card.reversedKeywords.resolve(locale).contains { $0.lowercased().contains(trimmed) }
            return revMatch
        }
    }
}

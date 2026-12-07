import Foundation
import Testing
@testable import TarotCore
@testable import TarotFeatures
@testable import TarotKit

@Suite("TarotApple Host Integration Tests")
struct AppStoreHostTests {
    @MainActor
    @Test("Default production store boots with dormant AI & Membership invisible to user")
    func storeBootsWithDormantCapabilitiesHidden() {
        let suiteName = "io.cosine.tarot.hosttests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName) ?? .standard
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = TarotAppStore(userDefaults: defaults)
        #expect(store.featureFlags.enableAIChat == false)
        #expect(store.featureFlags.enableMembership == false)
        #expect(store.shouldShowAIConsultationEntry == false)
        #expect(store.shouldShowMembershipUI == false)
        #expect(store.deck.count == 78)
    }
}

import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotFeatures
import TarotKit

@MainActor
public struct TarotSceneView: View {
    @Bindable var store: TarotAppStore

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some View {
        TarotThemeContainer(preferences: store.preferences) {
            TarotRootView(store: store)
        }
    }
}

@MainActor
public struct TarotWindowCommands: Commands {
    private let store: TarotAppStore

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some Commands {
        CommandMenu("Tarot") {
            Button(TarotStrings.tabSanctuary.resolve(store.locale)) {
                store.selectedTab = .sanctuary
            }
            .keyboardShortcut("1", modifiers: .command)

            Button(TarotStrings.tabCompendium.resolve(store.locale)) {
                store.selectedTab = .compendium
            }
            .keyboardShortcut("2", modifiers: .command)

            Button(TarotStrings.tabPlayground.resolve(store.locale)) {
                store.selectedTab = .playground
            }
            .keyboardShortcut("3", modifiers: .command)

            Button(TarotStrings.tabJournal.resolve(store.locale)) {
                store.selectedTab = .journal
            }
            .keyboardShortcut("4", modifiers: .command)
        }
    }
}

import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotFeatures
import TarotKit

#if os(macOS)
import AppKit

@main
struct TarotMacApp: App {
    @State private var store = TarotAppStore()

    var body: some Scene {
        WindowGroup("星璃塔罗 · Aether Tarot", id: "main") {
            TarotSceneView(store: store)
                .frame(minWidth: 960, minHeight: 660)
        }
        .defaultSize(width: 1220, height: 820)
        .windowStyle(.hiddenTitleBar)
        .windowToolbarStyle(.unified(showsTitle: false))
        .commands {
            TarotWindowCommands(store: store)
        }

        MenuBarExtra {
            Button(TarotStrings.dailyDrawTitle.resolve(store.locale)) {
                NSApp.activate()
                store.selectedTab = .sanctuary
                store.startDailyQuickDraw()
            }
            Divider()
            Menu(TarotStrings.languageLabel.resolve(store.locale)) {
                ForEach(TarotLocale.allCases) { locale in
                    Button(locale.displayName) {
                        store.setLocale(locale)
                    }
                }
            }
            Divider()
            Button("Quit") {
                NSApp.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        } label: {
            Label("Aether Tarot", systemImage: "sparkles")
        }
        .menuBarExtraStyle(.menu)

        Settings {
            TarotThemeContainer(preferences: store.preferences) {
                TarotSettingsView(store: store, isEmbeddedInMacSettings: true)
                    .frame(width: 600, height: 520)
            }
        }
    }
}
#endif

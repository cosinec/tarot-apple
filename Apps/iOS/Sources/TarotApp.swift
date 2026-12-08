import Foundation
import SwiftUI
import TarotCore
import TarotFeatures
import TarotKit

@main
struct TarotApp: App {
    @State private var store: TarotAppStore = {
        if ProcessInfo.processInfo.arguments.contains("--ui-testing") {
            let suiteName = "io.cosine.tarot.uitesting"
            let defaults = UserDefaults(suiteName: suiteName) ?? .standard
            defaults.removePersistentDomain(forName: suiteName)
            return TarotAppStore(userDefaults: defaults)
        }
        return TarotAppStore()
    }()

    var body: some Scene {
        WindowGroup {
            TarotSceneView(store: store)
        }
        .commands {
            TarotWindowCommands(store: store)
        }
    }
}

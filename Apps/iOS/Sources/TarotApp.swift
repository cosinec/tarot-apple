import SwiftUI
import TarotCore
import TarotFeatures
import TarotKit

@main
struct TarotApp: App {
    @State private var store = TarotAppStore()

    var body: some Scene {
        WindowGroup {
            TarotSceneView(store: store)
        }
        .commands {
            TarotWindowCommands(store: store)
        }
    }
}

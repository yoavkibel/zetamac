import GameCore
import SwiftUI

@main
struct MathRushApp: App {
    @State private var model = GameModel(store: JSONGameStore(fileURL: JSONGameStore.defaultFileURL))

    var body: some Scene {
        // A single window, so two windows can't drive the same round.
        Window("MathRush", id: "main") {
            RootView(model: model)
                .frame(minWidth: 480, minHeight: 440)
        }
        .defaultSize(width: 640, height: 520)
    }
}

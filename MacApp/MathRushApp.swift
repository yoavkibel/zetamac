import GameCore
import SwiftUI

@main
struct MathRushApp: App {
    @State private var model = makeModel()

    var body: some Scene {
        // A single window, so two windows can't drive the same round.
        Window("MathRush", id: "main") {
            RootView(model: model)
                .frame(minWidth: 1000, minHeight: 640)
        }
        .defaultSize(width: 1180, height: 820)
    }

    private static func makeModel() -> GameModel {
        #if DEBUG
        // For trying things out without touching real progress.
        if ProcessInfo.processInfo.environment["MATHRUSH_IN_MEMORY"] != nil,
           let memory = try? SwiftDataGameStore(url: nil) {
            return GameModel(store: memory)
        }
        #endif
        do {
            return GameModel(store: try SwiftDataGameStore(
                url: SwiftDataGameStore.defaultURL,
                legacyFile: SwiftDataGameStore.defaultLegacyFile))
        } catch {
            // Leave the file on disk alone and let the game run without saving.
            guard let memory = try? SwiftDataGameStore(url: nil) else {
                fatalError("SwiftData could not create an in-memory store: \(error)")
            }
            return GameModel(
                store: memory,
                permanentError: "Progress will not be saved: \(error.localizedDescription)")
        }
    }
}

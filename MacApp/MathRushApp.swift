import GameCore
import SwiftUI

@main
struct MathRushApp: App {
    @State private var model = makeModel()

    var body: some Scene {
        // A single window, so two windows can't drive the same round.
        Window("SumDrill", id: "main") {
            RootView(model: model)
                .frame(minWidth: 1000, minHeight: 640)
        }
        .defaultSize(width: 1180, height: 820)
        .commands {
            // The stock item only says that no help is available. These open in the
            // browser, so the app itself still needs no network access.
            CommandGroup(replacing: .help) {
                Link("SumDrill Support", destination: URL(string: "https://yoavkibel.github.io/sumdrill/")!)
                Link("Privacy Policy", destination: URL(string: "https://yoavkibel.github.io/sumdrill/privacy.html")!)
            }
        }
    }

    private static func makeModel() -> GameModel {
        #if DEBUG
        // For trying things out without touching real progress.
        if ProcessInfo.processInfo.environment["MATHRUSH_IN_MEMORY"] != nil,
           let memory = try? SwiftDataGameStore(url: nil) {
            let model = GameModel(store: memory)
            // MATHRUSH_PROMOTION=2 opens a promotion without playing five levels.
            if let number = ProcessInfo.processInfo.environment["MATHRUSH_PROMOTION"].flatMap(Int.init),
               let rank = Rank(rawValue: number) {
                model.showPromotion(rank)
            }
            return model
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

import GameCore
import SwiftUI

struct HomeView: View {
    let model: GameModel

    var body: some View {
        VStack(spacing: 20) {
            Text("MathRush").font(.largeTitle.bold())
            if let best = model.personalBest {
                Text("Personal best: \(best)").foregroundStyle(.secondary)
            }
            Button("Start") { model.start() }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
            HStack {
                Button("Settings") { model.screen = .settings }
                Button("History") { model.screen = .history }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

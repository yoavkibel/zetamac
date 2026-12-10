import GameCore
import SwiftUI

struct ReadyView: View {
    let model: GameModel

    var body: some View {
        let level = model.progress.currentLevel
        VStack(spacing: 12) {
            Text("Level \(level.number)").font(.system(size: 56, weight: .bold, design: .rounded))
            Text("Solve \(level.target) in 120 seconds").font(.title2)
            Text("Press Return or Play to start")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

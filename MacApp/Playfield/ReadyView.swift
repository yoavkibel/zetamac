import DesignSystem
import GameCore
import SwiftUI

struct ReadyView: View {
    let model: GameModel

    var body: some View {
        let level = model.progress.currentLevel
        VStack(spacing: 12) {
            Text("Level \(level.number)")
                .font(Theme.Fonts.rounded(60, .heavy))
                .foregroundStyle(Theme.ink)
            Text("Solve \(level.target) in 120 seconds")
                .font(Theme.Fonts.title)
                .foregroundStyle(Theme.grape)
            Text("Press Return or Play to start")
                .font(Theme.Fonts.body)
                .foregroundStyle(Theme.inkSoft)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

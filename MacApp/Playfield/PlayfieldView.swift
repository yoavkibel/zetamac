import DesignSystem
import GameCore
import SwiftUI

/// Ready screen, the running round, or its result. Training only uses it for the last two.
struct PlayfieldView: View {
    let model: GameModel

    var body: some View {
        VStack(spacing: 0) {
            switch model.screen {
            case .ready: ReadyView(model: model)
            case .playing: RoundView(model: model)
            case .results: ResultsView(model: model)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.white)
    }
}

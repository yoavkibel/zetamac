import DesignSystem
import GameCore
import SwiftUI

/// The running round or its result.
struct PlayfieldView: View {
    let model: GameModel

    var body: some View {
        VStack(spacing: 0) {
            switch model.screen {
            case .ready: EmptyView()
            case .playing: RoundView(model: model)
            case .results: ResultsView(model: model)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}

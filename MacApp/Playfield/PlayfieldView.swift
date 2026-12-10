import DesignSystem
import GameCore
import SwiftUI

/// The left side: ready screen, the running round, or its result.
struct PlayfieldView: View {
    let model: GameModel

    var body: some View {
        VStack(spacing: 0) {
            switch model.screen {
            case .home: ReadyView(model: model)
            case .playing: RoundView(model: model)
            case .results: ResultsView(model: model)
            }
            if let error = model.storageError {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .padding(8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.white)
    }
}

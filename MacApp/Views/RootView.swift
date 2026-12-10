import GameCore
import SwiftUI

struct RootView: View {
    let model: GameModel

    var body: some View {
        VStack(spacing: 0) {
            switch model.screen {
            case .home: HomeView(model: model)
            case .playing: GameView(model: model)
            case .results: ResultsView(model: model)
            case .settings: SettingsView(model: model)
            case .history: HistoryView(model: model)
            }
            if let error = model.storageError {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .padding(8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

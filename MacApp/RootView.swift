import GameCore
import SwiftUI

struct RootView: View {
    @Bindable var model: GameModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                PlayfieldView(model: model)
                    .frame(width: geometry.size.width * 0.6)
                ProgressionPanel(model: model)
                    .frame(width: geometry.size.width * 0.4)
            }
        }
        // The candy palette is a light design.
        .preferredColorScheme(.light)
        .sheet(item: $model.sheet) { sheet in
            switch sheet {
            case .practice: PracticeSheet(model: model)
            case .history: HistorySheet(model: model)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { model.refreshStreak() }
        }
    }
}

import DesignSystem
import GameCore
import SwiftUI

struct RootView: View {
    @Bindable var model: GameModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        HStack(spacing: 0) {
            NavRail(
                items: GameModel.Page.allCases.enumerated().map { index, page in
                    NavItem(id: index, title: page.title, symbol: page.symbol)
                },
                selection: GameModel.Page.allCases.firstIndex(of: model.page) ?? 0,
                onSelect: { model.show(GameModel.Page.allCases[$0]) })
                .disabled(model.screen == .playing)
            VStack(spacing: 0) {
                page
                if let error = model.storageError {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .padding(8)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Theme.white)
        // The candy palette is a light design.
        .preferredColorScheme(.light)
        .sheet(item: $model.sheet) { sheet in
            switch sheet {
            case .customDrill: CustomDrillSheet(model: model)
            case .history: HistorySheet(model: model)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { model.refreshStreak() }
        }
    }

    @ViewBuilder private var page: some View {
        switch model.page {
        case .home:
            HomeView(model: model)
        case .levels:
            GeometryReader { geometry in
                HStack(spacing: 0) {
                    PlayfieldView(model: model)
                        .frame(width: geometry.size.width * 0.6)
                    ProgressionPanel(model: model)
                        .frame(width: geometry.size.width * 0.4)
                }
            }
        case .training:
            if model.screen == .ready {
                TrainingView(model: model)
            } else {
                PlayfieldView(model: model)
            }
        }
    }
}

private extension GameModel.Page {
    var title: String {
        switch self {
        case .home: "Home"
        case .levels: "Levels"
        case .training: "Training"
        }
    }

    var symbol: String {
        switch self {
        case .home: "house.fill"
        case .levels: "map.fill"
        case .training: "dumbbell.fill"
        }
    }
}

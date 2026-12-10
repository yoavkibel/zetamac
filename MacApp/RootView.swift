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
        .background(Theme.background)
        // Also turns off the keyboard shortcuts underneath, so a cutscene can't be lost to ⌘↩.
        .disabled(model.promotion != nil)
        .promotionOverlay(
            promotionInfo, delay: model.isPromotionReplay ? 0 : 0.9, onClose: model.dismissPromotion)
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

    private var promotionInfo: PromotionInfo? {
        guard let rank = model.promotion, let previous = rank.previous,
              let level = model.progress.table.level(rank.firstLevel - 1)
        else { return nil }
        return PromotionInfo(
            rank: rank.rawValue, title: rank.title, previousTitle: previous.title,
            tagline: rank.tagline, mentorLine: MentorAdvice.promotion(to: rank),
            level: level.number, stars: model.progress.stars(on: level))
    }

    @ViewBuilder private var page: some View {
        switch model.page {
        case .home:
            HStack(spacing: 0) {
                if model.screen == .ready {
                    HomeView(model: model)
                } else {
                    PlayfieldView(model: model)
                }
                YouPanel(model: model)
                    .padding([.vertical, .trailing], 20)
            }
        case .training:
            HStack(spacing: 0) {
                if model.screen == .ready {
                    TrainingView(model: model)
                } else {
                    PlayfieldView(model: model)
                }
                StudyPanel(model: model)
                    .padding([.vertical, .trailing], 20)
            }
        }
    }
}

private extension GameModel.Page {
    var title: String {
        switch self {
        case .home: "Career"
        case .training: "Training"
        }
    }

    var symbol: String {
        switch self {
        case .home: "chart.line.uptrend.xyaxis"
        case .training: "dumbbell.fill"
        }
    }
}

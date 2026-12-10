import DesignSystem
import GameCore
import SwiftUI

/// The career page: Marty and the chart of levels.
struct HomeView: View {
    let model: GameModel

    var body: some View {
        let progress = model.progress
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Your career")
                    .font(Theme.Fonts.serif(28))
                    .foregroundStyle(Theme.ink)
                Text("\(progress.rank.title.uppercased()) · LEVEL \(progress.currentLevel.number) OF \(progress.table.levels.count)")
                    .font(Theme.Fonts.label)
                    .foregroundStyle(Theme.inkSoft)
            }
            MentorBubble(advice: model.advice)
            LevelMapView(
                nodes: nodes, avatarRank: progress.rank.rawValue, celebration: celebration,
                onSelect: model.play(level:))
                .clipShape(.rect(cornerRadius: Theme.Radius.large))
                .panel()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var nodes: [MapNode] {
        let progress = model.progress
        return progress.table.levels.map { level in
            let state: LevelState =
                if level == progress.currentLevel && !progress.isCompleted(level) { .current }
                else if progress.isCompleted(level) { .completed(stars: progress.stars(on: level)) }
                else { .locked }
            var detail = "Level \(level.number), target \(level.target)"
            if let time = progress.bestTimes[level.number] {
                detail += ", fastest \(Int(time.rounded(.up))) seconds"
            } else if let best = progress.bestScores[level.number] {
                detail += ", best \(best)"
            }
            if state == .locked { detail += ", locked" }
            let rank = Rank(level: level.number)
            // Not tied to `state`: the map decides, as it lags behind during a celebration.
            let milestone = level.number == rank.firstLevel && rank.previous != nil ? rank : nil
            let label: String? =
                if state == .current { "TARGET \(level.target)" }
                else if state == .locked { milestone?.title.uppercased() }
                else { nil }
            return MapNode(
                number: level.number, state: state, detail: detail, label: label,
                unlocksRank: milestone?.rawValue)
        }
    }

    private var celebration: MapCelebration? {
        guard let summary = model.summary, summary.completedNewLevel, let level = summary.level
        else { return nil }
        return MapCelebration(id: summary.result.id, level: level.number)
    }
}

struct MentorBubble: View {
    let advice: MentorAdvice

    var body: some View {
        SpeechBubble(advice.message, speaker: "Marty, Senior PM", tint: tint)
    }

    private var tint: Color {
        switch advice.mood {
        case .idle: Theme.gold
        case .happy: Theme.accent
        case .encouraging: Theme.loss
        }
    }
}

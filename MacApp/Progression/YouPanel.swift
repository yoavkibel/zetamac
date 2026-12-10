import DesignSystem
import GameCore
import SwiftUI

/// The right side of Home: the character, the numbers and the Play button.
/// Nothing here animates, so it can stay up during a round.
struct YouPanel: View {
    let model: GameModel

    static let width: CGFloat = 296

    var body: some View {
        let progress = model.progress
        let rank = progress.rank
        let stars = progress.table.levels.reduce(0) { $0 + progress.stars(on: $1) }
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(rank.title)
                    .font(Theme.Fonts.serif(20))
                    .foregroundStyle(Theme.ink)
                Text(rank.tagline)
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.inkSoft)
            }
            AvatarCard(rank: rank.rawValue)
                .frame(minHeight: 150, maxHeight: 380)

            HStack(spacing: 8) {
                StatTile(
                    value: Scoring.personalBest(for: .standard, in: model.history).map(String.init) ?? "–",
                    label: "Best")
                StatTile(value: "\(progress.xp)", label: "XP")
                StatTile(value: "\(stars)", label: "Stars")
            }

            StreakCandles(count: model.dailyStreak, isActive: model.playedToday)

            promotion(progress)

            Spacer(minLength: 0)

            Button("Play level \(progress.currentLevel.number)") { model.playCurrentLevel() }
                .buttonStyle(EdgeButtonStyle.primary)
                // No Return shortcut after a round: keys still being typed must not restart.
                .keyboardShortcut(model.screen == .ready ? .defaultAction : nil)
                .disabled(model.screen == .playing)
            Button("All history") { model.sheet = .history }
                .buttonStyle(.plain)
                .font(Theme.Fonts.body)
                .foregroundStyle(model.history.isEmpty || model.screen == .playing ? Theme.inkSoft : Theme.accent)
                .frame(maxWidth: .infinity)
                .disabled(model.screen == .playing || model.history.isEmpty)
        }
        .card()
        .frame(width: Self.width)
        .frame(maxHeight: .infinity)
    }

    @ViewBuilder private func promotion(_ progress: LevelProgress) -> some View {
        if let next = progress.rank.next {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(next.title) at level \(next.firstLevel)")
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.inkSoft)
                ProgressBar(
                    value: Double(progress.currentLevel.number - progress.rank.firstLevel)
                        / Double(Rank.levelsPerRank))
                    .accessibilityLabel("Progress to promotion")
            }
        }
    }
}

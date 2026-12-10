import DesignSystem
import GameCore
import SwiftUI

/// The right side of Home: the character, the numbers and the Play button.
/// Nothing here animates, so it can stay up during a round.
struct YouPanel: View {
    let model: GameModel
    @State private var isHoveringCharacter = false

    static let width: CGFloat = 296

    var body: some View {
        let progress = model.progress
        let rank = model.shownRank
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
            character(rank)

            HStack(spacing: 8) {
                StatTile(
                    value: Scoring.personalBest(for: .standard, in: model.history).map(String.init) ?? "–",
                    label: "Best")
                StatTile(value: "\(progress.xp)", label: "XP")
                StatTile(value: "\(stars)", label: "Stars")
            }

            StreakCandles(count: model.dailyStreak, isActive: model.playedToday)

            nextPromotion(progress, from: rank)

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

    /// The character window. Clicking it plays the last promotion again.
    private func character(_ rank: Rank) -> some View {
        let canReplay = rank.previous != nil && model.screen != .playing
        return Button {
            model.showPromotion(rank)
        } label: {
            AvatarCard(rank: rank.rawValue)
                .overlay(alignment: .bottom) {
                    if canReplay && isHoveringCharacter {
                        Text("↻  REPLAY PROMOTION")
                            .font(Theme.Fonts.label)
                            .foregroundStyle(Theme.ink)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .panel()
                            .padding(.bottom, 12)
                    }
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        // `disabled` would dim the art, so a click that can't replay is just ignored.
        .allowsHitTesting(canReplay)
        .focusable(canReplay)
        .onHover { isHoveringCharacter = $0 }
        .accessibilityLabel(canReplay ? "Replay promotion" : rank.title)
        .promotionSource()
        .frame(minHeight: 150, maxHeight: 380)
    }

    @ViewBuilder private func nextPromotion(_ progress: LevelProgress, from rank: Rank) -> some View {
        if let next = rank.next {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(next.title) at level \(next.firstLevel)")
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.inkSoft)
                ProgressBar(
                    value: Double(progress.currentLevel.number - rank.firstLevel)
                        / Double(Rank.levelsPerRank))
                    .accessibilityLabel("Progress to promotion")
            }
        }
    }
}

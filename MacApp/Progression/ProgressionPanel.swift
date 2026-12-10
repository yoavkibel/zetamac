import DesignSystem
import GameCore
import SwiftUI

/// The right side: header, mascot, level map and footer.
struct ProgressionPanel: View {
    let model: GameModel

    private var isPlaying: Bool { model.screen == .playing }

    var body: some View {
        let progress = model.progress
        VStack(spacing: 0) {
            header
            LevelMapView(nodes: nodes, celebration: celebration, onSelect: model.play(level:))
                .disabled(isPlaying)
            footer(progress)
        }
        .background(Theme.cream)
    }

    private var header: some View {
        let advice = model.advice
        return VStack(spacing: 10) {
            HStack {
                Text("MathRush")
                    .font(Theme.Fonts.title)
                    .foregroundStyle(Theme.grape)
                Spacer()
                LevelBadge(level: model.progress.currentLevel.number)
            }
            HStack(spacing: 6) {
                Mascot(Mascot.Pose(advice.mood))
                    .frame(width: 76, height: 76)
                SpeechBubble(advice.message)
                Spacer(minLength: 0)
            }
        }
        .padding(16)
    }

    private func footer(_ progress: LevelProgress) -> some View {
        VStack(spacing: 10) {
            HStack {
                Text("\(progress.xp) XP")
                    .font(Theme.Fonts.label)
                    .foregroundStyle(Theme.ink)
                Spacer()
                StreakFlame(count: model.dailyStreak, isActive: model.playedToday)
            }
            HStack(spacing: 10) {
                ProgressBar(value: progress.currentLevelFraction)
                Text("\(progress.bestScores[progress.currentLevel.number] ?? 0) / \(progress.currentLevel.target)")
                    .font(Theme.Fonts.body.monospacedDigit())
                    .foregroundStyle(Theme.inkSoft)
            }
            HStack(spacing: 12) {
                Menu {
                    Button("Training") { model.show(.training) }
                    Button("History") { model.sheet = .history }
                } label: {
                    Image(systemName: "list.bullet")
                }
                .menuStyle(.button)
                .buttonStyle(CandyButtonStyle.icon)
                .menuIndicator(.hidden)
                .fixedSize()
                .accessibilityLabel("Menu")

                Button("Play") { model.playCurrentLevel() }
                    .buttonStyle(CandyButtonStyle.primary)
                    // No Return shortcut after a round: keys still being typed must not restart.
                    .keyboardShortcut(model.screen == .ready ? .defaultAction : nil)
            }
            .disabled(isPlaying)
        }
        .padding(16)
    }

    private var nodes: [MapNode] {
        let progress = model.progress
        return progress.table.levels.map { level in
            let state: LevelState =
                if level == progress.currentLevel && !progress.isCompleted(level) { .current }
                else if progress.isCompleted(level) { .completed(stars: progress.stars(on: level)) }
                else { .locked }
            var detail = "Level \(level.number), target \(level.target)"
            if let best = progress.bestScores[level.number] { detail += ", best \(best)" }
            if state == .locked { detail += ", locked" }
            return MapNode(number: level.number, state: state, detail: detail)
        }
    }

    private var celebration: MapCelebration? {
        guard let summary = model.summary, summary.completedNewLevel, let level = summary.level
        else { return nil }
        return MapCelebration(id: summary.result.id, level: level.number)
    }
}

extension Mascot.Pose {
    init(_ mood: MascotAdvice.Mood) {
        self = switch mood {
        case .idle: .idle
        case .happy: .happy
        case .encouraging: .encouraging
        }
    }
}

import DesignSystem
import GameCore
import SwiftUI

struct HomeView: View {
    let model: GameModel

    var body: some View {
        let progress = model.progress
        let stars = progress.table.levels.reduce(0) { $0 + progress.stars(on: $1) }
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 8) {
                    Mascot(Mascot.Pose(model.advice.mood))
                        .frame(width: 110, height: 110)
                    SpeechBubble(model.advice.message)
                    Spacer(minLength: 0)
                }

                HStack(spacing: 12) {
                    Button("Continue level \(progress.currentLevel.number)") { model.playCurrentLevel() }
                        .buttonStyle(CandyButtonStyle.primary)
                        .keyboardShortcut(.defaultAction)
                    Button("Training") { model.show(.training) }
                        .buttonStyle(CandyButtonStyle.secondary)
                }

                HStack(spacing: 12) {
                    StatTile(value: "\(progress.xp)", label: "XP")
                    StatTile(value: "\(model.dailyStreak)", label: "Day streak")
                    StatTile(
                        value: Scoring.personalBest(for: .standard, in: model.history).map(String.init) ?? "–",
                        label: "Best at 120 s")
                    StatTile(value: "\(stars)", label: "Stars")
                }

                recentRounds
            }
            .padding(28)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.cream)
    }

    private var recentRounds: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Recent rounds").font(Theme.Fonts.button).foregroundStyle(Theme.ink)
                Spacer()
                if !model.history.isEmpty {
                    Button("All history") { model.sheet = .history }
                }
            }
            if model.history.isEmpty {
                Text("Nothing yet. Your first round will show up here.")
                    .foregroundStyle(Theme.inkSoft)
            }
            ForEach(model.history.suffix(5).reversed()) { result in
                HStack {
                    Text(roundName(result)).foregroundStyle(Theme.ink)
                    Spacer()
                    Text(result.date, format: .dateTime.month().day().hour().minute())
                        .foregroundStyle(Theme.inkSoft)
                    Text("\(result.score)")
                        .font(Theme.Fonts.button.monospacedDigit())
                        .foregroundStyle(Theme.grape)
                        .frame(width: 52, alignment: .trailing)
                }
            }
        }
        .font(Theme.Fonts.body)
        .card()
    }
}

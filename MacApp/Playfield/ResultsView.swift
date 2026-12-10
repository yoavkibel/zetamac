import DesignSystem
import GameCore
import SwiftUI

struct ResultsView: View {
    let model: GameModel

    var body: some View {
        VStack(spacing: 16) {
            if let summary = model.summary {
                let result = summary.result
                if summary.level != nil {
                    MentorBubble(advice: model.advice)
                        .frame(maxWidth: 480)
                }
                Text(title(summary)).font(Theme.Fonts.title)
                if summary.level != nil {
                    StarRow(count: summary.stars).font(.largeTitle)
                }
                // A cleared level is judged by its time, anything else by its score.
                Text(result.finishTime.map(seconds) ?? "\(result.score)")
                    .font(Theme.Fonts.number(80))
                    .foregroundStyle(Theme.accent)
                if let level = summary.level, result.finishTime != nil {
                    Text("\(result.score) solved · ★★★ within \(level.threeStarTime) s")
                        .foregroundStyle(Theme.inkSoft)
                } else {
                    Text(summary.isNewBest ? "New personal best!" : "Personal best: \(summary.personalBest)")
                        .foregroundStyle(Theme.inkSoft)
                }
                Grid(alignment: .leading, horizontalSpacing: 24, verticalSpacing: 6) {
                    GridRow {
                        Text("Problems per minute")
                        Text(result.problemsPerMinute, format: .number.precision(.fractionLength(1)))
                    }
                    GridRow {
                        Text("Fastest answer")
                        if let fastest = result.fastestAnswer {
                            Text("\(fastest, format: .number.precision(.fractionLength(2))) s")
                        } else {
                            Text("none")
                        }
                    }
                }
                HStack(spacing: 12) {
                    Button("Done") { model.showReady() }
                        .keyboardShortcut(.cancelAction)
                        .buttonStyle(EdgeButtonStyle.secondary)
                    // Command-Return, so keys still being typed as time runs out can't restart.
                    Button("\(again(summary)) (⌘↩)") { model.playAgain() }
                        .keyboardShortcut(.return, modifiers: .command)
                        .buttonStyle(EdgeButtonStyle.primary)
                        .frame(width: 260)
                }
            }
        }
        .padding()
        .font(Theme.Fonts.body)
        .foregroundStyle(Theme.ink)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func seconds(_ time: TimeInterval) -> String {
        "\(time.formatted(.number.precision(.fractionLength(1)))) s"
    }

    private func title(_ summary: GameModel.Summary) -> String {
        guard let level = summary.level else { return "Time's up" }
        return summary.stars > 0 ? "Level \(level.number) cleared" : "Target was \(level.target)"
    }

    private func again(_ summary: GameModel.Summary) -> String {
        if summary.level == nil { return "Play again" }
        return summary.completedNewLevel ? "Next level" : "Retry"
    }
}

struct StarRow: View {
    let count: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: index < count ? "star.fill" : "star")
                    .foregroundStyle(Theme.gold)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("\(count) of 3 stars")
    }
}

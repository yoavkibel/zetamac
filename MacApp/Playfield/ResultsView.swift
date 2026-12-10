import GameCore
import SwiftUI

struct ResultsView: View {
    let model: GameModel

    var body: some View {
        VStack(spacing: 16) {
            if let summary = model.summary {
                let result = summary.result
                Text(title(summary)).font(.title.weight(.semibold))
                if summary.level != nil {
                    StarRow(count: summary.stars).font(.largeTitle)
                }
                Text("\(result.score)")
                    .font(.system(size: 80, weight: .bold, design: .rounded))
                Text(summary.isNewBest ? "New personal best!" : "Personal best: \(summary.personalBest)")
                    .foregroundStyle(.secondary)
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
                HStack {
                    Button("Done") { model.showHome() }
                        .keyboardShortcut(.cancelAction)
                    // Command-Return, so keys still being typed as time runs out can't restart.
                    Button("\(again(summary)) (⌘↩)") { model.playAgain() }
                        .keyboardShortcut(.return, modifiers: .command)
                        .buttonStyle(.borderedProminent)
                }
                .controlSize(.large)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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
                    .foregroundStyle(.yellow)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("\(count) of 3 stars")
    }
}

import GameCore
import SwiftUI

struct ResultsView: View {
    let model: GameModel

    var body: some View {
        VStack(spacing: 16) {
            if let summary = model.summary {
                let result = summary.result
                Text("Time's up").font(.title)
                StarRow(count: result.stars).font(.largeTitle)
                Text("\(result.score)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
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
            }
            HStack {
                Button("Home") { model.screen = .home }
                    .keyboardShortcut(.cancelAction)
                // Command-Return, so keys still being typed as time runs out can't restart.
                Button("Play again (⌘↩)") { model.start() }
                    .keyboardShortcut(.return, modifiers: .command)
                    .buttonStyle(.borderedProminent)
            }
            .controlSize(.large)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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

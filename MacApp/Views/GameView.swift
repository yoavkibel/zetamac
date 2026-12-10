import GameCore
import SwiftUI

struct GameView: View {
    let model: GameModel

    var body: some View {
        VStack(spacing: 32) {
            HStack {
                Text("Time: \(model.secondsLeft)")
                Spacer()
                Text("Score: \(model.round?.score ?? 0)")
            }
            .font(.title2.monospacedDigit())

            Spacer()

            Text(model.round?.problem.text ?? "")
                .font(.system(size: 64, weight: .semibold, design: .rounded))
                .monospacedDigit()

            AnswerField(onChange: model.submit, onCancel: model.quit)
                .frame(width: 220, height: 52)

            Spacer()

            Text("Esc to quit").font(.footnote).foregroundStyle(.secondary)
        }
        .padding(24)
        .task {
            while !Task.isCancelled {
                model.tick()
                try? await Task.sleep(for: .milliseconds(50))
            }
        }
    }
}

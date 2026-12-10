import GameCore
import SwiftUI

struct RoundView: View {
    let model: GameModel

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Text(model.roundLevel.map { "Level \($0.number) · target \($0.target)" } ?? "Practice")
                Spacer()
                Text("\(model.secondsLeft)s").monospacedDigit()
            }
            .font(.title3.weight(.semibold))

            ProgressView(value: Double(model.secondsLeft),
                         total: Double(model.round?.settings.duration ?? 1))
                .accessibilityLabel("Time left")

            HStack(spacing: 32) {
                Text("Score \(model.round?.score ?? 0)")
                Text("Combo \(model.round?.combo ?? 0)")
                    .foregroundStyle(.secondary)
            }
            .font(.title.monospacedDigit())

            Spacer()

            Text(model.round?.problem.text ?? "")
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.4)

            AnswerField(onChange: model.submit, onCancel: model.quit)
                .frame(width: 240, height: 52)

            Spacer()

            Text("Esc to quit").font(.footnote).foregroundStyle(.secondary)
        }
        .padding(28)
        .task {
            while !Task.isCancelled {
                model.tick()
                try? await Task.sleep(for: .milliseconds(50))
            }
        }
    }
}

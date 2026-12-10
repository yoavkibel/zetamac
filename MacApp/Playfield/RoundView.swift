import DesignSystem
import GameCore
import SwiftUI

struct RoundView: View {
    let model: GameModel

    private var title: String {
        if let level = model.roundLevel { return "Level \(level.number) · target \(level.target)" }
        return model.round.map { Drill.title(for: $0.settings) } ?? ""
    }

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Text(title)
                Spacer()
                Text("\(model.secondsLeft)s").monospacedDigit()
            }
            .font(Theme.Fonts.button)

            ProgressBar(
                value: Double(model.secondsLeft) / Double(model.round?.settings.duration ?? 1),
                tint: model.secondsLeft <= 10 ? Theme.bubblegum : Theme.grape,
                fullTint: Theme.grape)
                .accessibilityLabel("Time left")

            HStack(spacing: 32) {
                Text("Score \(model.round?.score ?? 0)")
                Text("Combo \(model.round?.combo ?? 0)")
                    .foregroundStyle(Theme.inkSoft)
            }
            .font(Theme.Fonts.title.monospacedDigit())

            Spacer()

            Text(model.round?.problem.text ?? "")
                .font(Theme.Fonts.rounded(76, .heavy))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.4)

            AnswerField(onChange: model.submit, onCancel: model.quit)
                .frame(width: 240, height: 52)
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .stroke(Theme.grape, lineWidth: 3)
                        .allowsHitTesting(false)
                }

            Spacer()

            Text("Esc to quit").font(Theme.Fonts.body).foregroundStyle(Theme.inkSoft)
        }
        .padding(28)
        .foregroundStyle(Theme.ink)
        .task {
            while !Task.isCancelled {
                model.tick()
                try? await Task.sleep(for: .milliseconds(50))
            }
        }
    }
}

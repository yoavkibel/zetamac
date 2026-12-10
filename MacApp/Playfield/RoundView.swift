import DesignSystem
import GameCore
import SwiftUI

struct RoundView: View {
    let model: GameModel

    private var title: String {
        if let level = model.roundLevel { return "Level \(level.number) · target \(level.target)" }
        return model.round.map { Drill.title(for: $0.settings) } ?? ""
    }

    private var duration: Int { model.round?.settings.duration ?? 1 }

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Text(title)
                Spacer()
                Text("\(model.secondsLeft)s").font(Theme.Fonts.number(20))
            }
            .font(Theme.Fonts.button)

            ProgressBar(
                value: Double(model.secondsLeft) / Double(duration),
                tint: model.secondsLeft <= 10 ? Theme.loss : Theme.accent,
                fullTint: Theme.accent)
                .accessibilityLabel("Time left")

            HStack(spacing: 32) {
                Text("Score \(model.round?.score ?? 0)")
                Text("Combo \(model.round?.combo ?? 0)")
                    .foregroundStyle(Theme.inkSoft)
            }
            .font(Theme.Fonts.number(22))

            if let level = model.roundLevel {
                // Written as time on the clock, to compare with the countdown above.
                Text("★★★ with \(duration - level.threeStarTime)s left · ★★ with \(duration - level.twoStarTime)s left")
                    .font(Theme.Fonts.label)
                    .foregroundStyle(Theme.gold)
            }

            Spacer()

            Text(model.round?.problem.text ?? "")
                .font(Theme.Fonts.number(72))
                .lineLimit(1)
                .minimumScaleFactor(0.4)

            AnswerField(onChange: model.submit, onCancel: model.quit)
                .frame(width: 240, height: 52)
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .stroke(Theme.accent, lineWidth: 3)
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

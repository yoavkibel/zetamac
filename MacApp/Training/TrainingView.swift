import DesignSystem
import GameCore
import SwiftUI

struct TrainingView: View {
    let model: GameModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("Training").font(Theme.Fonts.rounded(34, .heavy)).foregroundStyle(Theme.ink)
                    Spacer()
                    Picker("Round length", selection: Binding(
                        get: { model.settings.duration }, set: { model.setTrainingDuration($0) })
                    ) {
                        ForEach(Drill.durations, id: \.self) { Text("\($0) s").tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .fixedSize()
                }
                Text("Drills earn XP and keep your streak. They don't clear levels.")
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.inkSoft)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 210), spacing: 14)], spacing: 14) {
                    ForEach(Drill.all) { drill in
                        DrillCard(
                            title: drill.title,
                            detail: drill.detail,
                            best: best(drill.settings(duration: model.settings.duration))
                        ) {
                            model.start(drill)
                        }
                    }
                    DrillCard(
                        title: "Custom",
                        detail: "Your own ranges",
                        best: Drill.title(for: model.settings) == "Custom" ? best(model.settings) : nil
                    ) {
                        model.sheet = .customDrill
                    }
                }
            }
            .padding(28)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.cream)
    }

    private func best(_ settings: GameSettings) -> Int? {
        Scoring.personalBest(for: settings, in: model.history)
    }
}

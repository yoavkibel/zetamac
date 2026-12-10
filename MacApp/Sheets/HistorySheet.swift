import GameCore
import SwiftUI

struct HistorySheet: View {
    let model: GameModel

    var body: some View {
        VStack(spacing: 12) {
            Text("History").font(.title)
            if model.history.isEmpty {
                ContentUnavailableView("No rounds yet", systemImage: "clock")
            } else {
                List(model.history.reversed()) { result in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(result.date, format: .dateTime.day().month().year().hour().minute())
                            Text(roundName(result))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if let level = level(of: result) {
                            StarRow(count: level.stars(for: result.score))
                        }
                        Text("\(result.score)")
                            .font(.title2.monospacedDigit())
                            .frame(width: 60, alignment: .trailing)
                    }
                }
            }
            Button("Done") { model.sheet = nil }
                .keyboardShortcut(.cancelAction)
        }
        .padding()
        .frame(width: 440, height: 480)
    }

    private func level(of result: RoundResult) -> Level? {
        result.level.flatMap(model.progress.table.level)
    }

}

func roundName(_ result: RoundResult) -> String {
    if let level = result.level { return "Level \(level)" }
    return "\(Drill.title(for: result.settings)) · \(result.settings.duration) s"
}

import GameCore
import SwiftUI

struct HistoryView: View {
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
                            Text(MathOperation.allCases
                                .filter(result.settings.enabled.contains)
                                .map(\.symbol)
                                .joined(separator: " "))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        StarRow(count: result.stars)
                        Text("\(result.score)")
                            .font(.title2.monospacedDigit())
                            .frame(width: 60, alignment: .trailing)
                    }
                }
            }
            Button("Back") { model.screen = .home }
                .keyboardShortcut(.cancelAction)
        }
        .padding()
    }
}

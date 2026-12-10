import GameCore
import SwiftUI

/// The right side. Plain for now; the styled map comes with the design system.
struct ProgressionPanel: View {
    let model: GameModel

    private var isPlaying: Bool { model.screen == .playing }

    var body: some View {
        let progress = model.progress
        VStack(spacing: 12) {
            Text("MathRush · Level \(progress.currentLevel.number)").font(.title2.bold())
            Text(model.advice.message).multilineTextAlignment(.center)

            ScrollViewReader { proxy in
                List(progress.table.levels.reversed()) { level in
                    Button {
                        model.play(level: level.number)
                    } label: {
                        HStack {
                            Text("\(level.number)")
                            Spacer()
                            if progress.isCompleted(level) {
                                StarRow(count: progress.stars(on: level))
                            } else if level == progress.currentLevel {
                                Text("current")
                            } else {
                                Image(systemName: "lock.fill")
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(isPlaying || !progress.isUnlocked(level))
                }
                .onAppear { proxy.scrollTo(progress.currentLevel.number, anchor: .center) }
                .onChange(of: progress.currentLevel) { _, level in
                    proxy.scrollTo(level.number, anchor: .center)
                }
            }

            HStack {
                Text("\(progress.xp) XP")
                Spacer()
                Label("\(model.dailyStreak)", systemImage: "flame.fill")
            }
            ProgressView(value: progress.currentLevelFraction)
            HStack {
                Menu {
                    Button("Practice…") { model.sheet = .practice }
                    Button("History") { model.sheet = .history }
                } label: {
                    Image(systemName: "list.bullet")
                }
                .fixedSize()
                .accessibilityLabel("Menu")
                Button("Play") { model.playCurrentLevel() }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    .keyboardShortcut(model.screen == .home ? .defaultAction : nil)
            }
            .controlSize(.large)
            .disabled(isPlaying)
        }
        .padding()
    }
}

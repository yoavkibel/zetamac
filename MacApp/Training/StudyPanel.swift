import DesignSystem
import GameCore
import SwiftUI

/// The right side of Training: the character working late, and the assigned drill.
/// Nothing here animates, so it can stay up during a round.
struct StudyPanel: View {
    let model: GameModel

    /// Correct answers per extra layer of mess on the desk.
    private static let solvesPerClutter = 10

    var body: some View {
        let running = model.round
        let settings = running?.settings
            ?? model.transcript.assigned.settings(duration: model.settings.duration)
        let drill = Drill.matching(settings)
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("After hours")
                    .font(Theme.Fonts.serif(20))
                    .foregroundStyle(Theme.ink)
                Text("\(model.shownRank.studySpot) · 11:47 PM")
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.inkSoft)
            }
            StudyCard(rank: model.shownRank.rawValue, clutter: solved / Self.solvesPerClutter)
                .frame(minHeight: 150, maxHeight: 410)

            HStack(spacing: 8) {
                StatTile(
                    value: Scoring.personalBest(for: settings, in: model.history).map(String.init) ?? "–",
                    label: "Best")
                StatTile(value: "\(model.transcript.solvedToday + (running?.score ?? 0))", label: "Solved today")
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(running == nil ? "ASSIGNED TONIGHT" : "NOW DRILLING")
                    .font(Theme.Fonts.label)
                    .foregroundStyle(Theme.gold)
                Text(drill?.title ?? "Custom")
                    .font(Theme.Fonts.serif(20))
                    .foregroundStyle(Theme.ink)
                Text(drill?.detail ?? "Your own ranges")
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.inkSoft)
            }

            Spacer(minLength: 0)

            Button("Start drill") { model.start(model.transcript.assigned) }
                .buttonStyle(EdgeButtonStyle.primary)
                // No Return shortcut after a round: keys still being typed must not restart.
                .keyboardShortcut(model.screen == .ready ? .defaultAction : nil)
                .disabled(model.screen == .playing)
        }
        .card()
        .frame(width: YouPanel.width)
        .frame(maxHeight: .infinity)
    }

    /// The score the desk reflects: the running round, or the one on the results screen.
    private var solved: Int {
        switch model.screen {
        case .ready: 0
        case .playing: model.round?.score ?? 0
        case .results: model.summary?.result.score ?? 0
        }
    }
}

private extension Rank {
    var studySpot: String {
        switch self {
        case .freshman: "Library"
        case .mathClubKid: "Empty classroom"
        case .summerIntern: "Cubicle"
        case .analyst: "The bullpen"
        case .quant: "Glass office"
        case .hedgeFundManager: "Private study"
        }
    }
}

import DesignSystem
import GameCore
import SwiftUI

/// The training page: Marty and the report card of drills.
struct TrainingView: View {
    let model: GameModel

    private static let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                header
                MentorBubble(advice: .training(model.transcript))
                reportCard
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Training")
                    .font(Theme.Fonts.serif(28))
                    .foregroundStyle(Theme.ink)
                Text("\(model.shownRank.title.uppercased()) · AFTER HOURS")
                    .font(Theme.Fonts.label)
                    .foregroundStyle(Theme.inkSoft)
            }
            Spacer()
            Picker("Round length", selection: Binding(
                get: { model.settings.duration }, set: { model.setTrainingDuration($0) })
            ) {
                ForEach(Drill.durations, id: \.self) { Text("\($0) s").tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()
        }
    }

    private var reportCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Drill.Category.allCases, id: \.self) { category in
                VStack(alignment: .leading, spacing: 8) {
                    Text(category.title)
                        .font(Theme.Fonts.label)
                        .foregroundStyle(Theme.inkSoft)
                    LazyVGrid(columns: Self.columns, spacing: 8) {
                        ForEach(Drill.all.filter { $0.category == category }) { drill in
                            chip(drill)
                        }
                    }
                }
            }
            Divider()
            HStack {
                Button("Custom drill…") { model.sheet = .customDrill }
                    .buttonStyle(.plain)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                Spacer()
                if let best = customBest {
                    Text("BEST \(best)")
                        .font(Theme.Fonts.label)
                        .foregroundStyle(Theme.inkSoft)
                }
            }
            Text("Drills earn XP and keep your streak. They don't clear levels.")
                .font(Theme.Fonts.body)
                .foregroundStyle(Theme.inkSoft)
        }
        .card()
    }

    private func chip(_ drill: Drill) -> some View {
        let grade = model.transcript.grade(for: drill)
        return DrillChip(
            title: drill.title,
            grade: grade?.letter,
            isFailing: grade?.isFailing ?? false,
            isAssigned: drill == model.transcript.assigned
        ) {
            model.start(drill)
        }
        .help(drill.detail)
    }

    private var customBest: Int? {
        guard Drill.matching(model.settings) == nil else { return nil }
        return Scoring.personalBest(for: model.settings, in: model.history)
    }
}

private extension Drill.Category {
    var title: String {
        switch self {
        case .fundamentals: "FUNDAMENTALS"
        case .advanced: "ADVANCED"
        case .multiStep: "MULTI-STEP"
        }
    }
}

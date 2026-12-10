import GameCore
import SwiftUI

struct CustomDrillSheet: View {
    let model: GameModel
    @State private var draft: Draft

    init(model: GameModel) {
        self.model = model
        _draft = State(initialValue: Draft(model.settings))
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Custom drill").font(.title)
            Text("Rounds last \(model.settings.duration) seconds. Change that on the Training page.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Form {
                Section("Addition and subtraction") {
                    toggle("Addition", .add)
                    toggle("Subtraction", .subtract)
                    RangeRow(label: "First number", range: $draft.addLeft)
                    RangeRow(label: "Second number", range: $draft.addRight)
                }
                Section("Multiplication and division") {
                    toggle("Multiplication", .multiply)
                    toggle("Division", .divide)
                    RangeRow(label: "First number", range: $draft.mulLeft)
                    RangeRow(label: "Second number", range: $draft.mulRight)
                }
            }
            .formStyle(.grouped)

            if draft.settings == nil {
                Text("Turn on at least one operation. Ranges are whole numbers from \(IntRange.allowed.lowerBound) to \(IntRange.allowed.upperBound), low to high.")
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }

            HStack {
                Button("Restore defaults") { draft = Draft(.standard) }
                Spacer()
                Button("Cancel") { model.sheet = nil }
                    .keyboardShortcut(.cancelAction)
                Button("Save") {
                    save()
                    model.sheet = nil
                }
                .disabled(draft.settings == nil)
                Button("Start") {
                    if let settings = draft.settings {
                        save()
                        model.startTraining(settings)
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(draft.settings == nil)
            }
        }
        .padding()
        .frame(width: 480, height: 560)
    }

    private func save() {
        if let settings = draft.settings {
            model.update(settings: settings)
        }
    }

    private func toggle(_ title: String, _ operation: MathOperation) -> some View {
        Toggle(title, isOn: Binding(
            get: { draft.enabled.contains(operation) },
            set: { isOn in
                if isOn {
                    draft.enabled.insert(operation)
                } else {
                    draft.enabled.remove(operation)
                }
            }))
    }
}

/// Text being edited. It only becomes `GameSettings` once everything is valid.
private struct Draft {
    struct Bounds {
        var min: String
        var max: String

        init(_ range: IntRange) {
            min = String(range.min)
            max = String(range.max)
        }

        var range: IntRange? {
            guard let low = Int(min), let high = Int(max) else { return nil }
            return IntRange(low, high)
        }
    }

    var enabled: Set<MathOperation>
    var addLeft, addRight, mulLeft, mulRight: Bounds
    let duration: Int

    init(_ settings: GameSettings) {
        enabled = settings.enabled
        addLeft = Bounds(settings.addLeft)
        addRight = Bounds(settings.addRight)
        mulLeft = Bounds(settings.mulLeft)
        mulRight = Bounds(settings.mulRight)
        duration = settings.duration
    }

    var settings: GameSettings? {
        guard let a = addLeft.range, let b = addRight.range,
              let c = mulLeft.range, let d = mulRight.range
        else { return nil }
        let result = GameSettings(
            enabled: enabled, addLeft: a, addRight: b, mulLeft: c, mulRight: d, duration: duration)
        return result.isValid ? result : nil
    }
}

private struct RangeRow: View {
    let label: String
    @Binding var range: Draft.Bounds

    var body: some View {
        LabeledContent(label) {
            HStack {
                field("Lowest", text: $range.min)
                Text("to")
                field("Highest", text: $range.max)
            }
        }
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text)
            .labelsHidden()
            .multilineTextAlignment(.trailing)
            .frame(width: 80)
    }
}

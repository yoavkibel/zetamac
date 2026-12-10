import SwiftUI

/// One number with its name.
public struct StatTile: View {
    let value: String
    let label: String

    public init(value: String, label: String) {
        self.value = value
        self.label = label
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(Theme.Fonts.rounded(30, .heavy).monospacedDigit())
                .foregroundStyle(Theme.grape)
            Text(label)
                .font(Theme.Fonts.body)
                .foregroundStyle(Theme.inkSoft)
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}

/// A drill to start with one click.
public struct DrillCard: View {
    let title: String
    let detail: String
    let best: Int?
    let action: () -> Void
    @State private var isHovered = false

    public init(title: String, detail: String, best: Int?, action: @escaping () -> Void) {
        self.title = title
        self.detail = detail
        self.best = best
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(Theme.Fonts.button).foregroundStyle(Theme.ink)
                Text(detail).font(Theme.Fonts.body).foregroundStyle(Theme.inkSoft)
                Text(best.map { "Best \($0)" } ?? "Not tried yet")
                    .font(Theme.Fonts.label)
                    .foregroundStyle(Theme.grape)
                    .padding(.top, 4)
            }
            .card()
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.large)
                    .stroke(isHovered ? Theme.bubblegum : .clear, lineWidth: 3)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}

extension View {
    /// The white rounded surface shared by cards.
    public func card() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Theme.white, in: .rect(cornerRadius: Theme.Radius.large))
            .cardShadow()
    }
}

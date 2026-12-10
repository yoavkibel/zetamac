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
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased())
                .font(Theme.Fonts.number(10))
                .foregroundStyle(Theme.inkSoft)
            Text(value)
                .font(Theme.Fonts.number(22))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Theme.background, in: .rect(cornerRadius: Theme.Radius.small))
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
                Text(title).font(Theme.Fonts.serif(20)).foregroundStyle(Theme.ink)
                Text(detail).font(Theme.Fonts.body).foregroundStyle(Theme.inkSoft)
                Text(best.map { "BEST \($0)" } ?? "NOT TRIED YET")
                    .font(Theme.Fonts.label)
                    .foregroundStyle(Theme.accent)
                    .padding(.top, 4)
            }
            .card()
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.large)
                    .strokeBorder(isHovered ? Theme.accent : .clear, lineWidth: 2)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}

extension View {
    /// The bordered surface shared by cards and panels.
    public func card() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .panel()
    }

    public func panel() -> some View {
        background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.large))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.large)
                    .strokeBorder(Theme.border, lineWidth: 1.5)
                    .allowsHitTesting(false)
            }
    }
}

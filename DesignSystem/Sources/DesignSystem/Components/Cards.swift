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

/// A drill to start with one click, with its report-card grade.
public struct DrillChip: View {
    let title: String
    let grade: String?
    let isFailing: Bool
    let isAssigned: Bool
    let action: () -> Void
    @State private var isHovered = false

    /// A drill never played has no `grade`.
    public init(
        title: String, grade: String?, isFailing: Bool = false, isAssigned: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.grade = grade
        self.isFailing = isFailing
        self.isAssigned = isAssigned
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(grade ?? "NEW")
                    .font(Theme.Fonts.number(grade == nil ? 11 : 20))
                    .foregroundStyle(grade == nil ? Theme.inkSoft : isFailing ? Theme.loss : Theme.accent)
                    .frame(height: 24)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Theme.background, in: .rect(cornerRadius: Theme.Radius.small))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.small)
                    .strokeBorder(
                        isHovered ? Theme.accent : isAssigned ? Theme.gold : Theme.border,
                        lineWidth: 1.5)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityLabel("\(title), \(grade.map { "grade \($0)" } ?? "not tried yet")")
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

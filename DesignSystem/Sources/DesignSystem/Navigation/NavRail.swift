import SwiftUI

public struct NavItem: Identifiable, Equatable, Sendable {
    public let id: Int
    public let title: String
    public let symbol: String

    public init(id: Int, title: String, symbol: String) {
        self.id = id
        self.title = title
        self.symbol = symbol
    }
}

/// The icon sidebar. Command-1, 2 pick an item.
public struct NavRail: View {
    let items: [NavItem]
    let selection: Int
    let onSelect: (Int) -> Void
    @Environment(\.isEnabled) private var isEnabled

    public static let width: CGFloat = 92

    public init(items: [NavItem], selection: Int, onSelect: @escaping (Int) -> Void) {
        self.items = items
        self.selection = selection
        self.onSelect = onSelect
    }

    public var body: some View {
        VStack(spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                let isSelected = item.id == selection
                Button {
                    onSelect(item.id)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.symbol).font(.system(size: 22, weight: .bold))
                        Text(item.title).font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.inkSoft)
                    .frame(width: 76, height: 60)
                    .background(isSelected ? Theme.accent : .clear, in: .rect(cornerRadius: Theme.Radius.medium))
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: .command)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
            Spacer()
        }
        .padding(.top, 14)
        .frame(width: Self.width)
        .background(Theme.surface)
        .overlay(alignment: .trailing) { Theme.border.frame(width: 1) }
        .opacity(isEnabled ? 1 : 0.55)
    }
}

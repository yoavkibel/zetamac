import SwiftUI

public enum LevelState: Equatable, Sendable {
    case completed(stars: Int)
    case current
    case locked
}

/// A point on the chart.
public struct LevelNode: View {
    let number: Int
    let state: LevelState

    public init(number: Int, state: LevelState) {
        self.number = number
        self.state = state
    }

    /// The width and height of the largest node.
    public static let size: CGFloat = 52

    public var body: some View {
        let diameter = state == .current ? Self.size : 40
        Text("\(number)")
            .font(Theme.Fonts.number(state == .current ? 18 : 14))
            .foregroundStyle(text)
            .frame(width: diameter, height: diameter)
            .background(fill, in: .circle)
            .overlay(Circle().strokeBorder(ring, lineWidth: 3))
            .frame(width: Self.size, height: Self.size)
            .overlay(alignment: .bottom) {
                if case .completed(let stars) = state {
                    HStack(spacing: 1) {
                        ForEach(0..<3, id: \.self) { index in
                            Image(systemName: index < stars ? "star.fill" : "star")
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.gold)
                        }
                    }
                    .fixedSize()
                    .offset(y: 8)
                }
            }
            .contentShape(.circle)
    }

    private var fill: Color {
        switch state {
        case .completed: Theme.accent
        case .current: Theme.gold
        case .locked: Theme.surface
        }
    }

    private var ring: Color {
        switch state {
        case .completed: Theme.accent
        case .current: Theme.ink
        case .locked: Theme.locked
        }
    }

    private var text: Color {
        switch state {
        case .completed: Theme.onAccent
        case .current: Theme.background
        case .locked: Theme.inkSoft
        }
    }
}

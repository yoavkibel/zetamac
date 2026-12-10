import SwiftUI

public enum LevelState: Equatable, Sendable {
    case completed(stars: Int)
    case current
    case locked
}

public struct LevelNode: View {
    let number: Int
    let state: LevelState

    public init(number: Int, state: LevelState) {
        self.number = number
        self.state = state
    }

    /// The Figma component is 112 by 108; the map draws it at three quarters.
    public static let size = CGSize(width: 84, height: 81)

    public var body: some View {
        ZStack(alignment: .top) {
            Art(name: tile)
                .frame(width: 84, height: 69)
                .padding(.top, 12)
            switch state {
            case .completed(let stars):
                HStack(spacing: 1) {
                    ForEach(0..<3, id: \.self) { index in
                        Image(systemName: "star.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(index < stars ? Theme.sun : Theme.locked)
                            .shadow(color: Theme.ink.opacity(0.3), radius: 1)
                            .offset(y: index == 1 ? 0 : 4)
                    }
                }
            case .current, .locked:
                Text("\(number)")
                    .font(Theme.Fonts.rounded(20, .heavy))
                    .foregroundStyle(state == .current ? Theme.ink : Theme.white)
                    .padding(.top, 24)
            }
        }
        .frame(width: Self.size.width, height: Self.size.height)
    }

    private var tile: String {
        switch state {
        case .completed: "tile-completed"
        case .current: "tile-current"
        case .locked: "tile-locked"
        }
    }
}

/// Stepping stones from one node to the next one up.
public struct PathConnector: View {
    let from: CGPoint
    let to: CGPoint
    let isDone: Bool

    public var body: some View {
        Canvas { context, _ in
            for step in [0.36, 0.5, 0.64] {
                let center = CGPoint(x: from.x + (to.x - from.x) * step, y: from.y + (to.y - from.y) * step)
                let stone = CGRect(x: center.x - 6, y: center.y - 4, width: 12, height: 8)
                context.fill(Path(ellipseIn: stone.offsetBy(dx: 0, dy: 2)), with: .color(Theme.ink.opacity(0.15)))
                context.fill(Path(ellipseIn: stone), with: .color(isDone ? Theme.white : Theme.locked))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

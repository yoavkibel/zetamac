import SwiftUI

/// Vector art exported from Figma.
struct Art: View {
    let name: String

    var body: some View {
        Image(name, bundle: .module)
            .resizable()
            .scaledToFit()
            .accessibilityHidden(true)
    }
}

/// The player's character. `rank` runs from 1 (freshman) to 6 (hedge fund manager).
public struct Avatar: View {
    let rank: Int

    public init(rank: Int) {
        self.rank = rank
    }

    public var body: some View {
        Art(name: "avatar-\(rank)")
    }
}

/// The character standing in the room that goes with the rank. It fills the space it is given.
public struct AvatarCard: View {
    let rank: Int

    public init(rank: Int) {
        self.rank = rank
    }

    public var body: some View {
        Color.clear
            .overlay(alignment: .bottom) {
                Image("scenery-\(rank)", bundle: .module)
                    .resizable()
                    .scaledToFill()
                    .accessibilityHidden(true)
            }
            .overlay(alignment: .bottom) { Avatar(rank: rank) }
            .clipShape(.rect(cornerRadius: Theme.Radius.medium))
    }
}

/// The character working late in the room that goes with the rank. It fills the space it is given.
/// The desk gets messier in steps, with no animation, so it can change while someone is typing.
public struct StudyCard: View {
    /// The number of clutter layers.
    public static let maxClutter = 4

    let rank: Int
    let clutter: Int

    public init(rank: Int, clutter: Int) {
        self.rank = rank
        self.clutter = min(max(clutter, 0), Self.maxClutter)
    }

    public var body: some View {
        // Every layer shares one canvas, so filling the same frame keeps them lined up.
        Color.clear
            .overlay { layer("study-\(rank)") }
            .overlay {
                ForEach(0..<clutter, id: \.self) { layer("clutter-\($0 + 1)") }
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.medium))
            .accessibilityHidden(true)
    }

    private func layer(_ name: String) -> some View {
        Image(name, bundle: .module)
            .resizable()
            .scaledToFill()
    }
}

/// Marty, the senior PM.
public struct Mentor: View {
    public init() {}

    public var body: some View {
        Art(name: "mentor")
    }
}

/// The daily streak as a week of candles.
public struct StreakCandles: View {
    let count: Int
    let isActive: Bool

    private static let heights: [CGFloat] = [18, 26, 22, 34, 28, 38, 42]

    /// `isActive` is true once a round has been played today.
    public init(count: Int, isActive: Bool) {
        self.count = count
        self.isActive = isActive
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("STREAK · \(count) \(count == 1 ? "DAY" : "DAYS")")
                .font(Theme.Fonts.label)
                .foregroundStyle(Theme.inkSoft)
            HStack(alignment: .bottom, spacing: 14) {
                ForEach(Self.heights.indices, id: \.self) { index in
                    candle(index)
                }
            }
            .frame(height: 50, alignment: .bottom)
        }
        .accessibilityElement()
        .accessibilityLabel("\(count) day streak")
    }

    @ViewBuilder private func candle(_ index: Int) -> some View {
        if index < count {
            let height = Self.heights[index]
            RoundedRectangle(cornerRadius: 2)
                .frame(width: 16, height: height)
                .padding(.vertical, 4)
                .background(Rectangle().frame(width: 2))
                // Dimmed until today's round keeps the streak alive.
                .foregroundStyle(Theme.accent.opacity(isActive ? 1 : 0.45))
        } else {
            RoundedRectangle(cornerRadius: 2)
                .fill(Theme.locked)
                .frame(width: 16, height: 8)
                .padding(.bottom, 4)
        }
    }
}

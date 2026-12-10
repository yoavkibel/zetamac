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

public struct Mascot: View {
    public enum Pose: String, Sendable {
        case idle, happy, encouraging
    }

    let pose: Pose

    public init(_ pose: Pose) {
        self.pose = pose
    }

    public var body: some View {
        Art(name: "mascot-\(pose.rawValue)")
    }
}

public struct Landmark: View {
    public enum Kind: String, CaseIterable, Sendable {
        case abacus, blocks, fern, lollipop, fountain
    }

    let kind: Kind

    public init(_ kind: Kind) {
        self.kind = kind
    }

    public var body: some View {
        Art(name: "landmark-\(kind.rawValue)")
    }
}

public struct StreakFlame: View {
    let count: Int
    let isActive: Bool

    /// `isActive` is true once a round has been played today.
    public init(count: Int, isActive: Bool) {
        self.count = count
        self.isActive = isActive
    }

    public var body: some View {
        HStack(spacing: 4) {
            Art(name: isActive ? "flame-active" : "flame-cold")
                .frame(height: 24)
            Text("\(count)")
                .font(Theme.Fonts.label)
                .foregroundStyle(isActive ? Theme.tangerine : Theme.inkSoft)
        }
        .accessibilityElement()
        .accessibilityLabel("\(count) day streak")
    }
}

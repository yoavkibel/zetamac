import SwiftUI

public struct LevelBadge: View {
    let level: Int

    public init(level: Int) {
        self.level = level
    }

    public var body: some View {
        Text("LV \(level)")
            .font(Theme.Fonts.label)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 5)
            .background {
                Capsule().fill(Theme.sunDark).offset(y: 4)
                Capsule().fill(Theme.sun)
            }
            .accessibilityLabel("Level \(level)")
    }
}

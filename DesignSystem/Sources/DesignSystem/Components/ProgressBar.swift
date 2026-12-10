import SwiftUI

public struct ProgressBar: View {
    let value: Double
    let tint: Color
    let fullTint: Color

    /// `value` runs from 0 to 1. The defaults match the Figma variants: sun while partial, mint when full.
    public init(value: Double, tint: Color = Theme.sun, fullTint: Color = Theme.mint) {
        self.value = min(1, max(0, value))
        self.tint = tint
        self.fullTint = fullTint
    }

    public var body: some View {
        GeometryReader { geometry in
            Capsule()
                .fill(value >= 1 ? fullTint : tint)
                .frame(width: geometry.size.width * value)
        }
        .frame(height: 14)
        .background(Capsule().fill(Theme.locked.opacity(0.6)))
        .accessibilityElement()
        .accessibilityValue("\(Int(value * 100)) percent")
    }
}

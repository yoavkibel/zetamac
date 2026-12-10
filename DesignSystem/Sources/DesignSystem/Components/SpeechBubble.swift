import SwiftUI

public struct SpeechBubble: View {
    let message: String

    /// The tail points left, toward the mascot.
    public init(_ message: String) {
        self.message = message
    }

    public var body: some View {
        Text(message)
            .font(Theme.Fonts.body)
            .foregroundStyle(Theme.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .padding(.leading, Self.tail)
            .background(Bubble().fill(Theme.white).cardShadow())
    }

    private nonisolated static let tail: CGFloat = 11

    private struct Bubble: Shape {
        func path(in rect: CGRect) -> Path {
            let box = CGRect(x: rect.minX + tail, y: rect.minY, width: rect.width - tail, height: rect.height)
            var tip = Path()
            tip.move(to: CGPoint(x: rect.minX, y: rect.midY))
            tip.addLine(to: CGPoint(x: box.minX + 1, y: rect.midY - 8))
            tip.addLine(to: CGPoint(x: box.minX + 1, y: rect.midY + 8))
            tip.closeSubpath()
            return Path(roundedRect: box, cornerRadius: Theme.Radius.medium).union(tip)
        }
    }
}

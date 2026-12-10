import SwiftUI

/// A line from someone, next to their portrait.
public struct SpeechBubble: View {
    let speaker: String
    let message: String
    let tint: Color

    /// `tint` colors the speaker's name.
    public init(_ message: String, speaker: String, tint: Color = Theme.gold) {
        self.message = message
        self.speaker = speaker
        self.tint = tint
    }

    public var body: some View {
        HStack(spacing: 12) {
            Mentor()
                .frame(width: 80, height: 80)
            VStack(alignment: .leading, spacing: 4) {
                Text(speaker)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(tint)
                Text(message)
                    .font(Theme.Fonts.serif(16))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .panel()
        .accessibilityElement(children: .combine)
    }
}

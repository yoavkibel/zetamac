import SwiftUI

/// What a promotion cutscene shows.
public struct PromotionInfo: Hashable, Sendable {
    /// The rank being entered, from 2 to 6.
    public let rank: Int
    public let title: String
    public let previousTitle: String
    public let tagline: String
    public let mentorLine: String
    /// The level whose clearing earned it.
    public let level: Int
    public let stars: Int

    public init(
        rank: Int, title: String, previousTitle: String, tagline: String, mentorLine: String,
        level: Int, stars: Int
    ) {
        self.rank = rank
        self.title = title
        self.previousTitle = previousTitle
        self.tagline = tagline
        self.mentorLine = mentorLine
        self.level = level
        self.stars = stars
    }
}

/// The 720×450 stage at one moment. Everything is a function of `time`, in seconds, so the
/// cutscene can be skipped, frozen or jumped to its end.
struct PromotionStage: View {
    let info: PromotionInfo
    let time: Double
    let onClose: () -> Void

    static let size = CGSize(width: 720, height: 450)
    /// When the promotion card takes over from the story.
    private static let storyLength = 6.9
    /// When the card has finished moving.
    private static let cardLength = 1.8

    /// Only the freshman's promotion has a story so far; the others go straight to the card.
    static func cardStart(rank: Int) -> Double { rank == 2 ? storyLength : 0 }
    static func duration(rank: Int) -> Double { cardStart(rank: rank) + cardLength }

    var body: some View {
        let card = time - Self.cardStart(rank: info.rank)
        ZStack(alignment: .topLeading) {
            if card < 0 {
                FreshmanStory(info: info, time: time)
                SkipButton(action: onClose)
            } else {
                PromotionCard(info: info, time: card, onClose: onClose)
            }
            // A flash covers the change from the story to the card.
            if info.rank == 2 {
                Color.white
                    .opacity(card < 0 ? ramp(card, -0.15, 0) : 1 - ramp(card, 0, 0.35))
                    .allowsHitTesting(false)
            }
        }
        .frame(width: Self.size.width, height: Self.size.height, alignment: .topLeading)
        .clipped()
    }
}

/// How far `time` is from `start` to `end`, from 0 to 1.
func ramp(_ time: Double, _ start: Double, _ end: Double) -> Double {
    min(1, max(0, (time - start) / (end - start)))
}

private struct SkipButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("SKIP  esc")
                .font(Theme.Fonts.label)
                .foregroundStyle(Theme.ink)
                .stagePill()
        }
        .buttonStyle(.plain)
        .keyboardShortcut(.cancelAction)
        .accessibilityLabel("Skip")
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

extension View {
    /// A small label that floats over the art.
    func stagePill() -> some View {
        padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.small))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.small)
                    .strokeBorder(Theme.border, lineWidth: 1.5)
            }
            .contentShape(.rect)
    }
}

/// "Stage/Promotion card" in Figma.
private struct PromotionCard: View {
    let info: PromotionInfo
    let time: Double
    let onClose: () -> Void

    private static let candleHeights: [CGFloat] = [18, 26, 22, 36, 48, 64]

    var body: some View {
        ZStack(alignment: .topLeading) {
            Theme.surface
            AvatarCard(rank: info.rank)
                .frame(width: 240, height: 372)
                .scaleEffect(1.08 - 0.08 * ramp(time, 0, 0.4), anchor: .bottom)
                .offset(x: 32, y: 39)

            Group {
                Text("PROMOTED")
                    .font(Theme.Fonts.number(14))
                    .foregroundStyle(Theme.gold)
                    .offset(y: 48)
                Text(info.title)
                    .font(Theme.Fonts.serif(40))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(width: 384, alignment: .leading)
                    .offset(y: 70)
                Text(info.tagline)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.inkSoft)
                    .offset(y: 124)
                candles
                Text("\(info.previousTitle.uppercased())  →  \(info.title.uppercased())")
                    .font(Theme.Fonts.number(11))
                    .foregroundStyle(Theme.inkSoft)
                    .offset(y: 276)
                mentor
                    .offset(y: 302)
                    .opacity(ramp(time, 1.1, 1.35))
                Button("Back to work", action: onClose)
                    .buttonStyle(EdgeButtonStyle.primary)
                    .keyboardShortcut(.cancelAction)
                    .frame(width: 384)
                    .offset(y: 386)
            }
            .offset(x: 304)
        }
    }

    /// A rising chart that prints one candle at a time. The third one is a down day.
    private var candles: some View {
        ForEach(Self.candleHeights.indices, id: \.self) { index in
            let height = Self.candleHeights[index]
            let shown = ramp(time, 0.3 + Double(index) * 0.12, 0.45 + Double(index) * 0.12)
            let base = 262 - CGFloat(index) * 6
            RoundedRectangle(cornerRadius: 2)
                .frame(width: 20, height: height)
                .padding(.vertical, 7)
                .background(Rectangle().frame(width: 2))
                .foregroundStyle(index == 2 ? Theme.loss : Theme.accent)
                .scaleEffect(y: shown, anchor: .bottom)
                .opacity(shown)
                .offset(x: CGFloat(index) * 34, y: base - height - 7)
        }
    }

    private var mentor: some View {
        HStack(spacing: 10) {
            Mentor()
                .frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: 4) {
                Text("Marty, Senior PM")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.gold)
                Text(info.mentorLine)
                    .font(Theme.Fonts.serif(15))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(6)
        .frame(width: 384, height: 76)
        .background(Theme.background, in: .rect(cornerRadius: Theme.Radius.large))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.large)
                .strokeBorder(Theme.accent, lineWidth: 1.5)
        }
    }
}

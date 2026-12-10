import SwiftUI

/// The variables and styles of the "MathRush" collection in Figma, under the same names.
public enum Theme {
    public static let ink = Color(hex: 0x2B2250)
    public static let inkSoft = Color(hex: 0x6F6794)
    public static let white = Color(hex: 0xFFFFFF)
    public static let cream = Color(hex: 0xFFF6EA)
    public static let sky = Color(hex: 0xDDF2FF)
    public static let ground = Color(hex: 0xCDEBD9)
    public static let grape = Color(hex: 0x7A4FE0)
    public static let grapeDark = Color(hex: 0x5632AE)
    public static let bubblegum = Color(hex: 0xFF5FA2)
    public static let bubblegumDark = Color(hex: 0xD63D7E)
    public static let mint = Color(hex: 0x43CB83)
    public static let mintDark = Color(hex: 0x2A9A5F)
    public static let sun = Color(hex: 0xFFC93C)
    public static let sunDark = Color(hex: 0xE39A10)
    public static let tangerine = Color(hex: 0xFF8A2A)
    public static let locked = Color(hex: 0xCFCADB)
    public static let lockedDark = Color(hex: 0xA59EBB)

    public enum Radius {
        public static let small: CGFloat = 8
        public static let medium: CGFloat = 14
        public static let large: CGFloat = 22
    }

    public enum Fonts {
        public static let title = rounded(24, .heavy)
        public static let button = rounded(20, .heavy)
        public static let label = rounded(16, .heavy)
        public static let body = rounded(14, .semibold)

        public static func rounded(_ size: CGFloat, _ weight: Font.Weight) -> Font {
            .system(size: size, weight: weight, design: .rounded)
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255)
    }
}

extension View {
    /// The "shadow/card" effect style.
    public func cardShadow() -> some View {
        shadow(color: Theme.ink.opacity(0.14), radius: 6, y: 4)
    }
}

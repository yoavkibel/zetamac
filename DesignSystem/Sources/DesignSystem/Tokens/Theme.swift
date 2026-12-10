import SwiftUI

/// The variables of the "Finance" collection in Figma, under the same names.
/// Light is "old money", dark is a trading terminal; each color set follows the system appearance.
public enum Theme {
    public static let background = Color("background", bundle: .module)
    public static let surface = Color("surface", bundle: .module)
    public static let border = Color("border", bundle: .module)
    public static let ink = Color("ink", bundle: .module)
    public static let inkSoft = Color("inkSoft", bundle: .module)
    public static let accent = Color("accent", bundle: .module)
    public static let accentDark = Color("accentDark", bundle: .module)
    public static let onAccent = Color("onAccent", bundle: .module)
    public static let loss = Color("loss", bundle: .module)
    public static let gold = Color("gold", bundle: .module)
    public static let locked = Color("locked", bundle: .module)

    public enum Radius {
        public static let small: CGFloat = 6
        public static let medium: CGFloat = 10
        public static let large: CGFloat = 12
    }

    /// New York for headings, SF Mono for numbers, SF for everything else.
    public enum Fonts {
        public static let title = serif(24)
        public static let button = Font.system(size: 17, weight: .semibold)
        public static let label = number(12)
        public static let body = Font.system(size: 14)

        public static func serif(_ size: CGFloat) -> Font {
            .system(size: size, weight: .bold, design: .serif)
        }

        public static func number(_ size: CGFloat) -> Font {
            .system(size: size, weight: .bold, design: .monospaced)
        }
    }
}

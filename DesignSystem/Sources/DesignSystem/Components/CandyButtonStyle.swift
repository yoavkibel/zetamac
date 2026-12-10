import SwiftUI

/// PrimaryButton and IconButton in Figma: a flat face on a darker edge that sinks when pressed.
public struct CandyButtonStyle: ButtonStyle {
    let face: Color
    let edge: Color
    let expands: Bool
    let padding: CGFloat

    public static let primary = CandyButtonStyle(
        face: Theme.bubblegum, edge: Theme.bubblegumDark, expands: true, padding: 16)
    public static let secondary = CandyButtonStyle(
        face: Theme.grape, edge: Theme.grapeDark, expands: false, padding: 24)
    public static let icon = CandyButtonStyle(
        face: Theme.grape, edge: Theme.grapeDark, expands: false, padding: 0)

    public func makeBody(configuration: Configuration) -> some View {
        Face(style: self, configuration: configuration)
    }

    private struct Face: View {
        let style: CandyButtonStyle
        let configuration: Configuration
        @Environment(\.isEnabled) private var isEnabled
        @State private var isHovered = false

        var body: some View {
            let pressed = configuration.isPressed
            let face = !isEnabled ? Theme.locked : pressed ? style.edge : style.face
            let shape = RoundedRectangle(cornerRadius: Theme.Radius.medium)
            configuration.label
                .font(Theme.Fonts.button)
                .foregroundStyle(isEnabled ? Theme.white : Theme.inkSoft)
                .padding(.horizontal, style.padding)
                .frame(maxWidth: style.expands ? .infinity : nil)
                .frame(minWidth: 48, minHeight: 48)
                .background {
                    shape.fill(face)
                    shape.fill(Theme.white.opacity(isHovered && isEnabled && !pressed ? 0.15 : 0))
                }
                .offset(y: pressed ? 5 : 0)
                .background(shape.fill(isEnabled ? style.edge : Theme.lockedDark).offset(y: 5))
                .padding(.bottom, 5)
                .contentShape(shape)
                .onHover { isHovered = $0 }
        }
    }
}

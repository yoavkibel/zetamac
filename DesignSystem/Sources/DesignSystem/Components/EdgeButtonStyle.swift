import SwiftUI

/// PrimaryButton and IconButton in Figma: a flat face on a darker edge that sinks when pressed.
public struct EdgeButtonStyle: ButtonStyle {
    let isProminent: Bool

    public static let primary = EdgeButtonStyle(isProminent: true)
    public static let secondary = EdgeButtonStyle(isProminent: false)

    public func makeBody(configuration: Configuration) -> some View {
        Face(isProminent: isProminent, configuration: configuration)
    }

    private struct Face: View {
        let isProminent: Bool
        let configuration: Configuration
        @Environment(\.isEnabled) private var isEnabled
        @State private var isHovered = false

        var body: some View {
            let pressed = configuration.isPressed
            let face = !isEnabled ? Theme.locked : isProminent ? Theme.accent : Theme.surface
            let edge = !isEnabled ? Theme.border : isProminent ? Theme.accentDark : Theme.border
            let text = !isEnabled ? Theme.inkSoft : isProminent ? Theme.onAccent : Theme.ink
            let shape = RoundedRectangle(cornerRadius: Theme.Radius.medium)
            configuration.label
                .font(Theme.Fonts.button)
                .foregroundStyle(text)
                .padding(.horizontal, 20)
                .frame(maxWidth: isProminent ? .infinity : nil)
                .frame(minHeight: 44)
                .background {
                    shape.fill(face)
                    shape.fill(Theme.ink.opacity(isHovered && isEnabled && !pressed ? 0.08 : 0))
                    if !isProminent { shape.strokeBorder(Theme.border, lineWidth: 1.5) }
                }
                .offset(y: pressed ? 4 : 0)
                .background(shape.fill(edge).offset(y: 4))
                .padding(.bottom, 4)
                .contentShape(shape)
                .onHover { isHovered = $0 }
        }
    }
}

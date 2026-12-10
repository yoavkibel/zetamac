import SwiftUI

private struct PromotionSourceKey: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = value ?? nextValue()
    }
}

extension View {
    /// Marks the view the cutscene grows out of and shrinks back into.
    public func promotionSource() -> some View {
        anchorPreference(key: PromotionSourceKey.self, value: .bounds) { $0 }
    }

    /// Plays `info` over this view after `delay` seconds. `onClose` is called once it has gone.
    public func promotionOverlay(
        _ info: PromotionInfo?, delay: Double, onClose: @escaping () -> Void
    ) -> some View {
        overlayPreferenceValue(PromotionSourceKey.self) { anchor in
            if let info {
                GeometryReader { proxy in
                    PromotionOverlay(
                        info: info, delay: delay, source: anchor.map { proxy[$0] }, space: proxy.size,
                        onClose: onClose)
                }
                .id(info)
            }
        }
    }
}

/// The dimmed window with the stage in the middle. Skip, Esc and a click outside close it.
private struct PromotionOverlay: View {
    let info: PromotionInfo
    let delay: Double
    let source: CGRect?
    let space: CGSize
    let onClose: () -> Void

    private enum Phase { case waiting, open, closing }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var isFocused: Bool
    @State private var phase = Phase.waiting
    @State private var start = Date()
    @State private var isFinished = false

    var body: some View {
        let isOpen = phase == .open
        let rect = isOpen || reduceMotion ? stageRect : source ?? stageRect.insetBy(dx: 180, dy: 110)
        let fill = max(rect.width / PromotionStage.size.width, rect.height / PromotionStage.size.height)
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.large)

        ZStack(alignment: .topLeading) {
            Color.black
                .opacity(isOpen ? 0.6 : 0)
                .contentShape(.rect)
                // A click that was meant for the results screen should not close it unseen.
                .onTapGesture { if Date().timeIntervalSince(start) > 0.5 { close() } }
                .ignoresSafeArea()

            stage
                .scaleEffect(fill)
                .frame(width: rect.width, height: rect.height)
                .overlay {
                    // On the way back the stage turns into the new character window.
                    AvatarCard(rank: info.rank)
                        .opacity(phase == .closing && !reduceMotion ? 1 : 0)
                        .allowsHitTesting(false)
                }
                .clipShape(shape)
                .overlay { shape.strokeBorder(Theme.border, lineWidth: 1.5).allowsHitTesting(false) }
                .contentShape(shape)
                .onTapGesture {}
                .opacity(phase == .waiting || (phase == .closing && reduceMotion) ? 0 : 1)
                .position(x: rect.midX, y: rect.midY)
        }
        .frame(width: space.width, height: space.height)
        // Digits still being typed as the round ended go nowhere.
        .focusable()
        .focusEffectDisabled()
        .focused($isFocused)
        .onKeyPress { press in
            if press.key == .escape { close() }
            return .handled
        }
        .task {
            isFocused = true
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled, phase == .waiting else { return }
            start = Date()
            withAnimation(.spring(duration: 0.5, bounce: 0.15)) { phase = .open }
            try? await Task.sleep(for: .seconds(PromotionStage.duration(rank: info.rank)))
            guard !Task.isCancelled else { return }
            isFinished = true
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityLabel("Promoted to \(info.title)")
    }

    private var stage: some View {
        let end = PromotionStage.duration(rank: info.rank)
        return TimelineView(.animation(paused: isFinished || reduceMotion || phase != .open)) { context in
            // Reduce Motion gets the finished card straight away.
            let time =
                if reduceMotion || isFinished { end }
                else if phase == .waiting { 0.0 }
                else { min(end, context.date.timeIntervalSince(start)) }
            PromotionStage(info: info, time: time, onClose: close)
        }
        .frame(width: PromotionStage.size.width, height: PromotionStage.size.height)
    }

    private var stageRect: CGRect {
        let size = PromotionStage.size
        let scale = min(1, (space.width - 80) / size.width, (space.height - 80) / size.height)
        let width = size.width * scale, height = size.height * scale
        return CGRect(x: (space.width - width) / 2, y: (space.height - height) / 2, width: width, height: height)
    }

    private func close() {
        guard phase != .closing else { return }
        guard phase == .open else { return onClose() }
        withAnimation(.easeInOut(duration: 0.3)) {
            phase = .closing
        } completion: {
            onClose()
        }
    }
}

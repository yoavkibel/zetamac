import SwiftUI

public struct MapNode: Identifiable, Equatable, Sendable {
    public let number: Int
    public let state: LevelState
    /// Shown as a tooltip and read by VoiceOver.
    public let detail: String
    public var id: Int { number }

    public init(number: Int, state: LevelState, detail: String) {
        self.number = number
        self.state = state
        self.detail = detail
    }
}

/// A level cleared just now: its tile flips and the player hops to the next one.
public struct MapCelebration: Equatable, Sendable {
    public let id: UUID
    public let level: Int

    public init(id: UUID, level: Int) {
        self.id = id
        self.level = level
    }
}

/// The winding path, level 1 at the bottom. It keeps the player's node in view.
public struct LevelMapView: View {
    let nodes: [MapNode]
    let celebration: MapCelebration?
    let onSelect: (Int) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stage = Stage.settled
    @State private var flipAngle = 0.0
    @State private var hop = 1.0

    /// `before` and `flipped` are the steps of a celebration.
    private enum Stage { case before, flipped, settled }

    private static let rowHeight: CGFloat = 76
    private static let topPadding: CGFloat = 56
    private static let bottomPadding: CGFloat = 24
    private static let winding: [CGFloat] = [0, 0.62, 1, 0.62, 0, -0.62, -1, -0.62]

    public init(nodes: [MapNode], celebration: MapCelebration?, onSelect: @escaping (Int) -> Void) {
        self.nodes = nodes
        self.celebration = celebration
        self.onSelect = onSelect
    }

    private var currentNumber: Int {
        nodes.first { $0.state == .current }?.number ?? nodes.last?.number ?? 1
    }

    public var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let swing = min(90, width * 0.24)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(nodes.reversed()) { node in
                            row(node, width: width, swing: swing)
                                .frame(width: width, height: Self.rowHeight)
                                .id(node.number)
                        }
                    }
                    .padding(.top, Self.topPadding)
                    .padding(.bottom, Self.bottomPadding)
                    .overlay(alignment: .topLeading) { token(width: width, swing: swing) }
                }
                .onAppear { proxy.scrollTo(currentNumber, anchor: .center) }
                .onChange(of: currentNumber) { _, number in
                    if celebration == nil { proxy.scrollTo(number, anchor: .center) }
                }
                .task(id: celebration) { await celebrate(proxy) }
            }
        }
        .background(
            LinearGradient(colors: [Theme.sky, Theme.ground], startPoint: .top, endPoint: .bottom))
    }

    private func offset(_ number: Int, swing: CGFloat) -> CGFloat {
        Self.winding[(number - 1) % Self.winding.count] * swing
    }

    /// While a celebration plays, the map lags behind the saved progress.
    private func shownState(_ node: MapNode) -> LevelState {
        guard let celebration, stage != .settled else { return node.state }
        if node.number == celebration.level, stage == .before { return .current }
        if node.number == celebration.level + 1 { return .locked }
        return node.state
    }

    private func row(_ node: MapNode, width: CGFloat, swing: CGFloat) -> some View {
        let x = offset(node.number, swing: swing)
        let state = shownState(node)
        return ZStack {
            if node.number < nodes.count {
                // The next node sits one row up, outside this row's bounds.
                PathConnector(
                    from: CGPoint(x: width / 2 + x, y: Self.rowHeight * 1.5),
                    to: CGPoint(x: width / 2 + offset(node.number + 1, swing: swing), y: Self.rowHeight * 0.5),
                    isDone: state != .current && state != .locked)
                    .frame(width: width, height: Self.rowHeight * 2)
                    .offset(y: -Self.rowHeight / 2)
            }
            if node.number.isMultiple(of: 5) {
                let kinds = Landmark.Kind.allCases
                Landmark(kinds[(node.number / 5 - 1) % kinds.count])
                    .frame(height: 112)
                    .offset(x: x > 0 ? x - 120 : x + 120)
            }
            Button {
                onSelect(node.number)
            } label: {
                LevelNode(number: node.number, state: state)
                    .rotation3DEffect(
                        .degrees(node.number == celebration?.level ? flipAngle : 0), axis: (0, 1, 0))
            }
            .buttonStyle(.plain)
            .disabled(state == .locked)
            .help(node.detail)
            .accessibilityLabel(node.detail)
            .offset(x: x)
        }
    }

    private func position(_ number: Int, width: CGFloat, swing: CGFloat) -> CGPoint {
        CGPoint(
            x: width / 2 + offset(number, swing: swing),
            y: Self.topPadding + CGFloat(nodes.count - number) * Self.rowHeight + Self.rowHeight / 2 - 40)
    }

    private func token(width: CGFloat, swing: CGFloat) -> some View {
        let end = position(currentNumber, width: width, swing: swing)
        let start = celebration.map { position($0.level, width: width, swing: swing) } ?? end
        return Art(name: "player-token")
            .frame(width: 34, height: 40)
            .modifier(Hop(progress: stage == .settled ? 1 : hop, from: start, to: end))
            .allowsHitTesting(false)
    }

    private func celebrate(_ proxy: ScrollViewProxy) async {
        flipAngle = 0
        guard let celebration, !reduceMotion else {
            stage = .settled
            proxy.scrollTo(currentNumber, anchor: .center)
            return
        }
        stage = .before
        hop = 0
        proxy.scrollTo(celebration.level, anchor: .center)
        do {
            try await Task.sleep(for: .milliseconds(500))
            withAnimation(.easeIn(duration: 0.18)) { flipAngle = 90 }
            try await Task.sleep(for: .milliseconds(180))
            stage = .flipped
            flipAngle = -90
            withAnimation(.easeOut(duration: 0.18)) { flipAngle = 0 }
            try await Task.sleep(for: .milliseconds(350))
            withAnimation(.easeInOut(duration: 0.55)) {
                hop = 1
                proxy.scrollTo(currentNumber, anchor: .center)
            }
            try await Task.sleep(for: .milliseconds(560))
        } catch {
            // A new round started. Jump to the final state.
            flipAngle = 0
        }
        stage = .settled
    }
}

/// Moves along an arc as `progress` goes from 0 to 1.
private struct Hop: ViewModifier, Animatable {
    var progress: Double
    let from: CGPoint
    let to: CGPoint

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        content.position(
            x: from.x + (to.x - from.x) * progress,
            y: from.y + (to.y - from.y) * progress - sin(.pi * progress) * 44)
    }
}

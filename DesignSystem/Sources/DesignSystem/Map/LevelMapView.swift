import SwiftUI

public struct MapNode: Identifiable, Equatable, Sendable {
    public let number: Int
    public let state: LevelState
    /// Shown as a tooltip and read by VoiceOver.
    public let detail: String
    /// Written beside the node.
    public let label: String?
    /// The rank reached at this level. Its character waits here, obscured, while the node is locked.
    public let unlocksRank: Int?
    public var id: Int { number }

    public init(
        number: Int, state: LevelState, detail: String, label: String? = nil,
        unlocksRank: Int? = nil
    ) {
        self.number = number
        self.state = state
        self.detail = detail
        self.label = label
        self.unlocksRank = unlocksRank
    }
}

/// A level cleared just now: its node flips and the player hops to the next one.
public struct MapCelebration: Equatable, Sendable {
    public let id: UUID
    public let level: Int

    public init(id: UUID, level: Int) {
        self.id = id
        self.level = level
    }
}

/// The career as a stock chart climbing to the upper right, one point per level.
/// It scrolls sideways only; the view follows the trend line up and down.
public struct LevelMapView: View {
    let nodes: [MapNode]
    let avatarRank: Int
    let celebration: MapCelebration?
    let onSelect: (Int) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @State private var stage = Stage.settled
    @State private var flipAngle = 0.0
    @State private var hop = 1.0
    @State private var scrollOffset: CGFloat = 0

    /// A scroll target. Its own type, so it can't collide with the ids `ForEach` gives the nodes.
    private struct Column: Hashable { let number: Int }

    /// `before` and `flipped` are the steps of a celebration.
    private enum Stage { case before, flipped, settled }

    private static let columnWidth: CGFloat = 92
    private static let rowHeight: CGFloat = 58
    private static let leading: CGFloat = 80
    private static let trailing: CGFloat = 200
    private static let top: CGFloat = 400
    private static let bottom: CGFloat = 400
    private static let tokenHeight: CGFloat = 96
    private static let previewHeight: CGFloat = 108
    /// How far each point strays from the straight trend, repeating.
    private static let jitter: [CGFloat] = [0, 9, -7, 11, -10, 4, -4]
    private static let space = "levelMap"

    public init(
        nodes: [MapNode], avatarRank: Int, celebration: MapCelebration?, onSelect: @escaping (Int) -> Void
    ) {
        self.nodes = nodes
        self.avatarRank = avatarRank
        self.celebration = celebration
        self.onSelect = onSelect
    }

    private var currentNumber: Int {
        nodes.first { $0.state == .current }?.number ?? nodes.last?.number ?? 1
    }

    private var contentSize: CGSize {
        let steps = CGFloat(max(0, nodes.count - 1))
        return CGSize(
            width: Self.leading + steps * Self.columnWidth + Self.trailing,
            height: Self.top + CGFloat(nodes.count) * Self.rowHeight + Self.bottom)
    }

    private func center(_ number: Int) -> CGPoint {
        CGPoint(
            x: Self.leading + CGFloat(number - 1) * Self.columnWidth,
            y: Self.top + (CGFloat(nodes.count - number) + 0.5) * Self.rowHeight
                + Self.jitter[(number - 1) % Self.jitter.count])
    }

    public var body: some View {
        GeometryReader { geometry in
            let viewport = geometry.size
            ScrollViewReader { proxy in
                ScrollView(.horizontal) {
                    ZStack(alignment: .topLeading) {
                        chart
                        previews
                        ForEach(nodes) { node in
                            button(node)
                        }
                        token
                    }
                    .frame(width: contentSize.width, height: contentSize.height, alignment: .topLeading)
                    .offset(y: camera(viewport))
                    .frame(width: contentSize.width, height: viewport.height, alignment: .topLeading)
                    .background(alignment: .leading) { anchors }
                    .background(offsetReader)
                }
                .scrollIndicators(.automatic)
                .coordinateSpace(name: Self.space)
                .task {
                    // Scrolling before the first layout pass does nothing.
                    try? await Task.sleep(for: .milliseconds(50))
                    if celebration == nil { show(currentNumber, in: proxy) }
                }
                .onChange(of: currentNumber) { _, number in
                    if celebration == nil { show(number, in: proxy) }
                }
                .task(id: celebration) { await celebrate(proxy) }
            }
        }
        .clipped()
    }

    /// How far to move the chart vertically: the trend under the middle sits a bit below center,
    /// but never so low that the node at the left edge drops out of view.
    private func camera(_ viewport: CGSize) -> CGFloat {
        min(
            viewport.height * 0.62 - trend(at: scrollOffset + viewport.width / 2),
            viewport.height - LevelNode.size - trend(at: scrollOffset + Self.leading))
    }

    /// The height of the straight trend line under a horizontal position.
    private func trend(at x: CGFloat) -> CGFloat {
        let number = max(1, min(CGFloat(nodes.count), (x - Self.leading) / Self.columnWidth + 1))
        return Self.top + (CGFloat(nodes.count) - number + 0.5) * Self.rowHeight
    }

    private var offsetReader: some View {
        GeometryReader { content in
            Color.clear.onChange(of: content.frame(in: .named(Self.space)).minX, initial: true) { _, minX in
                scrollOffset = -minX
            }
        }
    }

    /// One column per level, for the scroll view to aim at.
    private var anchors: some View {
        HStack(spacing: 0) {
            Color.clear.frame(width: Self.leading - Self.columnWidth / 2, height: 1)
            ForEach(nodes) { node in
                Color.clear.frame(width: Self.columnWidth, height: 1).id(Column(number: node.number))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func show(_ number: Int, in proxy: ScrollViewProxy) {
        proxy.scrollTo(Column(number: number), anchor: .center)
    }

    /// While a celebration plays, the map lags behind the saved progress.
    private func shownState(_ node: MapNode) -> LevelState {
        guard let celebration, stage != .settled else { return node.state }
        if node.number == celebration.level, stage == .before { return .current }
        if node.number == celebration.level + 1 { return .locked }
        return node.state
    }

    private func button(_ node: MapNode) -> some View {
        let state = shownState(node)
        return Button {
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
        .overlay(alignment: .leading) {
            if let label = node.label {
                Text(label)
                    .font(Theme.Fonts.label)
                    .foregroundStyle(Theme.gold)
                    .fixedSize()
                    .offset(x: LevelNode.size + 6, y: 6)
                    .allowsHitTesting(false)
            }
        }
        .position(center(node.number))
    }

    /// Grid lines, candles and the line through the levels.
    private var chart: some View {
        let size = contentSize
        let reached = currentNumber
        return ZStack(alignment: .topLeading) {
            Path { path in
                for y in stride(from: Self.top / 2, to: size.height, by: Self.rowHeight * 2) {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                }
            }
            .stroke(Theme.border.opacity(0.7), lineWidth: 1)
            candles(rising: true).fill(Theme.accent.opacity(0.25))
            candles(rising: false).fill(Theme.loss.opacity(0.25))
            line(from: reached, to: nodes.count)
                .stroke(Theme.locked, style: StrokeStyle(lineWidth: 4, dash: [8, 8]))
            line(from: 1, to: reached)
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: 4, lineJoin: .round))
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func line(from first: Int, to last: Int) -> Path {
        Path { path in
            guard first < last else { return }
            path.move(to: center(first))
            for number in (first + 1)...last {
                path.addLine(to: center(number))
            }
        }
    }

    /// Four candles per level. Every other one pulls back, as a chart does on the way up.
    private func candles(rising: Bool) -> Path {
        Path { path in
            guard nodes.count > 1 else { return }
            for number in 1..<nodes.count {
                let from = center(number)
                let to = center(number + 1)
                var open = from.y
                for step in 1...4 {
                    let trend = from.y + (to.y - from.y) * CGFloat(step) / 4
                    let close = step == 4 ? to.y : trend + (step.isMultiple(of: 2) ? 16 : -14)
                    // Up on screen means a smaller y.
                    if (close < open) == rising {
                        let x = from.x + (to.x - from.x) * (CGFloat(step) - 0.5) / 4
                        let high = min(open, close), body = max(6, abs(close - open))
                        path.addRect(CGRect(x: x - 1, y: high - 10, width: 2, height: body + 20))
                        path.addRoundedRect(
                            in: CGRect(x: x - 5, y: high, width: 10, height: body),
                            cornerSize: CGSize(width: 2, height: 2))
                    }
                    open = close
                }
            }
        }
    }

    /// The characters still to be unlocked: the next one greyed out, the rest blacked out.
    private var previews: some View {
        let locked = nodes.filter { $0.unlocksRank != nil && shownState($0) == .locked }
        return ForEach(locked) { node in
            if let rank = node.unlocksRank {
                let point = center(node.number)
                preview(rank, isNext: node.number == locked.first?.number)
                    .frame(width: Self.previewHeight * 0.65, height: Self.previewHeight)
                    .position(x: point.x, y: point.y - (LevelNode.size + Self.previewHeight) / 2)
                    .allowsHitTesting(false)
            }
        }
    }

    @ViewBuilder private func preview(_ rank: Int, isNext: Bool) -> some View {
        if isNext {
            Avatar(rank: rank)
                .grayscale(1)
                // The dark suits vanish into the dark background any fainter than this.
                .opacity(colorScheme == .dark ? 0.7 : 0.45)
        } else {
            Avatar(rank: rank)
                .colorMultiply(.black)
                // A rim, so the silhouette still reads on the dark background.
                .shadow(color: colorScheme == .dark ? Theme.inkSoft : .clear, radius: 1.5)
        }
    }

    private func tokenPosition(_ number: Int) -> CGPoint {
        let point = center(number)
        return CGPoint(x: point.x, y: point.y - (LevelNode.size + Self.tokenHeight) / 2)
    }

    private var token: some View {
        let end = tokenPosition(currentNumber)
        let start = celebration.map { tokenPosition($0.level) } ?? end
        return Avatar(rank: avatarRank)
            .frame(width: Self.tokenHeight * 0.65, height: Self.tokenHeight)
            .modifier(Hop(progress: stage == .settled ? 1 : hop, from: start, to: end))
            .allowsHitTesting(false)
    }

    private func celebrate(_ proxy: ScrollViewProxy) async {
        flipAngle = 0
        guard let celebration, !reduceMotion else {
            stage = .settled
            show(currentNumber, in: proxy)
            return
        }
        stage = .before
        hop = 0
        do {
            try await Task.sleep(for: .milliseconds(50))
            show(celebration.level, in: proxy)
            try await Task.sleep(for: .milliseconds(500))
            withAnimation(.easeIn(duration: 0.18)) { flipAngle = 90 }
            try await Task.sleep(for: .milliseconds(180))
            stage = .flipped
            flipAngle = -90
            withAnimation(.easeOut(duration: 0.18)) { flipAngle = 0 }
            try await Task.sleep(for: .milliseconds(350))
            withAnimation(.easeInOut(duration: 0.55)) {
                hop = 1
                show(currentNumber, in: proxy)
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

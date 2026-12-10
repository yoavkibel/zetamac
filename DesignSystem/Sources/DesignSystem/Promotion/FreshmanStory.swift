import SwiftUI

/// Freshman to math club kid: out of the dorm, across the quad, and a professor corrected.
/// Positions are the ones in the storyboard on the Figma "Promotions" page.
struct FreshmanStory: View {
    let info: PromotionInfo
    let time: Double

    private static let chalk = Color(red: 0.91, green: 0.94, blue: 0.91)
    private static let redChalk = Color(red: 1, green: 0.54, blue: 0.48)
    private static let yellowChalk = Color(red: 0.96, green: 0.91, blue: 0.69)
    private static let signInk = Color(red: 0.36, green: 0.27, blue: 0.20)

    private static let quadStart = 2.1
    private static let lectureStart = 4.1

    var body: some View {
        ZStack(alignment: .topLeading) {
            if time < Self.quadStart {
                dorm
            } else if time < Self.lectureStart {
                quad
            } else {
                lecture
            }
            // Dip to black between rooms.
            Color.black
                .opacity(max(dip(Self.quadStart), dip(Self.lectureStart)))
                .allowsHitTesting(false)
        }
        .frame(width: PromotionStage.size.width, height: PromotionStage.size.height, alignment: .topLeading)
    }

    private func dip(_ cut: Double) -> Double {
        max(0, 1 - abs(time - cut) / 0.15)
    }

    // MARK: - Beat 1

    private var dorm: some View {
        let walk = ramp(time, 0.4, 1.7)
        let exit = ramp(time, 1.7, 2.05)
        let stamp = ramp(time, 0.1, 0.35)
        return ZStack(alignment: .topLeading) {
            backdrop("scene-dorm")
            backdrop("scene-dorm-stink")
                .offset(y: 4 * sin(time * 5))
                .opacity(0.75 + 0.25 * sin(time * 3))
            flies
            Puppet(stride: walk > 0 && exit < 1 ? time * 2.6 : nil)
                .placed(
                    feet: CGPoint(x: 250 + 390 * walk + 8 * exit, y: 400 - 55 * exit),
                    scale: 0.85 - 0.2 * exit)
                .opacity(1 - ramp(exit, 0.5, 1))
            levelStamp
                .scaleEffect(2.4 - 1.4 * stamp, anchor: .topLeading)
                .rotationEffect(.degrees(-6 * (1 - stamp)))
                .opacity(stamp)
                .padding(16)
        }
    }

    private var levelStamp: some View {
        HStack(spacing: 8) {
            Text("LEVEL \(info.level) CLEARED")
                .font(Theme.Fonts.label)
            if info.stars > 0 {
                Text(String(repeating: "★", count: info.stars))
                    .font(.system(size: 13, weight: .semibold))
            }
        }
        .foregroundStyle(Theme.gold)
        .stagePill()
    }

    /// Two flies circling the laundry.
    private var flies: some View {
        ForEach(0..<2, id: \.self) { index in
            let angle = time * (index == 0 ? 7 : -5.5) + Double(index) * 2
            Circle()
                .fill(.black.opacity(0.75))
                .frame(width: 4, height: 4)
                .position(
                    x: 305 + (34 + 10 * Double(index)) * cos(angle),
                    y: 330 + 14 * sin(angle * 1.3))
        }
    }

    // MARK: - Beat 2

    private var quad: some View {
        let walk = ramp(time, Self.quadStart, 3.95)
        let local = time - Self.quadStart
        return ZStack(alignment: .topLeading) {
            backdrop("scene-quad")
            backdrop("scene-quad-clouds")
                .offset(x: -14 + 14 * local)
            sign("DORMS", font: Theme.Fonts.number(11), at: CGPoint(x: 41, y: 318))
            sign("MATH HALL", font: Theme.Fonts.serif(12), at: CGPoint(x: 420, y: 196))
            Puppet(stride: time * 2.6)
                .placed(
                    feet: CGPoint(x: 120 + 300 * walk, y: 405 - 75 * walk),
                    scale: 0.75 - 0.47 * walk)
                .opacity(1 - ramp(walk, 0.92, 1))
        }
        // A slow push toward the door.
        .scaleEffect(1 + 0.04 * local, anchor: UnitPoint(x: 0.58, y: 0.66))
    }

    private func sign(_ text: String, font: Font, at point: CGPoint) -> some View {
        Text(text)
            .font(font)
            .foregroundStyle(Self.signInk)
            .position(point)
    }

    // MARK: - Beat 3

    private var lecture: some View {
        let local = time - Self.lectureStart
        let isWilted = local > 2.0
        // The professor sags with a little squash as the point lands.
        let sag = isWilted ? 1 - ramp(local, 2.0, 2.3) : 0
        return ZStack(alignment: .topLeading) {
            backdrop("scene-lecture")
            proof(local)
            Puppet(stride: nil, tilt: 7, isPointing: local > 0.3)
                .placed(feet: CGPoint(x: 132, y: 400), scale: 0.85)
            Art(name: isWilted ? "cast-professor-wilted" : "cast-professor")
                .frame(width: 240, height: 372)
                .scaleEffect(x: 1 + 0.08 * sag, y: 1 - 0.08 * sag, anchor: .bottom)
                .placed(feet: CGPoint(x: 604, y: 400), scale: 0.85)
        }
    }

    /// The classic "proof" that 2 = 1, then the correction in chalk.
    private func proof(_ local: Double) -> some View {
        let lines = [
            "a = b", "a² = ab", "a² − b² = ab − b²", "(a + b)(a − b) = b(a − b)", "a + b = b", "2 = 1",
        ]
        return ZStack(alignment: .topLeading) {
            ForEach(lines.indices, id: \.self) { index in
                Text(lines[index])
                    .font(Theme.Fonts.serif(19))
                    .foregroundStyle(Self.chalk)
                    .position(x: 360, y: 72 + CGFloat(index) * 31)
            }
            Ellipse()
                .trim(from: 0, to: ramp(local, 0.5, 1.0))
                .stroke(Self.redChalk, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .frame(width: 150, height: 36)
                .position(x: 360, y: 196)
                .opacity(local > 0.5 ? 1 : 0)
            Path { path in
                path.move(to: CGPoint(x: 319, y: 232))
                path.addLine(to: CGPoint(x: 401, y: 220))
            }
            .trim(from: 0, to: ramp(local, 1.05, 1.3))
            .stroke(Self.redChalk, style: StrokeStyle(lineWidth: 4, lineCap: .round))
            .opacity(local > 1.05 ? 1 : 0)
            Text("a − b = 0. You divided by zero.")
                .font(Theme.Fonts.serif(17))
                .foregroundStyle(Self.yellowChalk)
                .fixedSize()
                .mask(alignment: .leading) {
                    Rectangle().scaleEffect(x: ramp(local, 1.35, 1.95), anchor: .leading)
                }
                .position(x: 360, y: 264)
        }
    }

    private func backdrop(_ name: String) -> some View {
        Art(name: name)
            .frame(width: PromotionStage.size.width, height: PromotionStage.size.height)
    }
}

/// The freshman cut into parts, so each foot can lift on its own.
private struct Puppet: View {
    /// Steps taken while walking, `nil` when standing.
    var stride: Double?
    var tilt = 0.0
    var isPointing = false

    var body: some View {
        let phase = stride.map { sin($0 * .pi) } ?? 0
        ZStack(alignment: .topLeading) {
            part("puppet-1-shadow")
            Group {
                part("puppet-1-foot-left").offset(y: -10 * max(0, phase))
                part("puppet-1-foot-right").offset(y: -10 * max(0, -phase))
                if isPointing {
                    // Behind the shirt, whose sleeve is raised to meet it.
                    // The arm's canvas is wider than the character's, to fit the chalk.
                    Art(name: "puppet-1-arm").frame(width: 300, height: 372)
                    part("puppet-1-body-pointing")
                } else {
                    part("puppet-1-body").offset(y: -4 * abs(phase))
                }
            }
            // Waddle from the feet.
            .rotationEffect(.degrees(tilt + 5 * phase), anchor: UnitPoint(x: 122 / 240, y: 347 / 372))
        }
        .frame(width: 240, height: 372, alignment: .topLeading)
    }

    private func part(_ name: String) -> some View {
        Art(name: name).frame(width: 240, height: 372)
    }
}

private extension View {
    /// Puts a 240×372 character so that the point between its feet lands on `feet`.
    func placed(feet: CGPoint, scale: CGFloat) -> some View {
        frame(width: 240, height: 372, alignment: .topLeading)
            .scaleEffect(scale, anchor: .topLeading)
            .offset(x: feet.x - 122 * scale, y: feet.y - 347 * scale)
    }
}

import Foundation

/// Draws what happens after a click on the parachute: the fall, then the crash.
struct CrashRenderer {
    let canvas: PixelCanvas
    let body: BodyRenderer
    let hidesEyes: Bool
    /// Seconds since the parachute was popped, or since he hit the ground.
    let time: Double

    /// How long he stays on the ground before he goes on with his life.
    static let duration = 3.4
    private static let standUpTime = 2.4
    private static let flatness = 8.0

    // MARK: Fall

    /// He waves his arms and legs under an empty canopy.
    func drawFall() {
        let panic = sin(time * 26)
        var pose = Pose()
        pose.eyes = hidesEyes ? .hidden : .wide
        pose.legSwing = panic * 2
        pose.leftHand = (-6, -7 + panic * 3)
        pose.rightHand = (4, -7 - panic * 3)
        let anchor = body.draw(pose)

        ParachuteRenderer(canvas: canvas).drawDeflating(above: anchor, time: time)
        // The air rushing out of the hole
        canvas.burst(44, 14, amount: progress(time, from: 0, to: 0.5), radius: 26, count: 14, colors: Palette.snow)
    }

    // MARK: Crash

    /// Flat on the ground and seeing stars, then he shakes it off.
    func drawCrash() {
        let standing = smooth(progress(time, from: Self.standUpTime, to: Self.standUpTime + 0.4))
        let isStandingUp = time > Self.standUpTime

        var pose = Pose()
        pose.gaze = 0
        pose.squash = Self.flatness * (1 - standing)
        pose.showsLegs = isStandingUp
        if isStandingUp {
            pose.eyes = .closed
            pose.shift = frame(time, rate: 14) % 2 == 0 ? 1 : -1
        } else {
            pose.eyes = .dizzy
            pose.lift = arc(progress(time, from: 0.08, to: 0.34)) * 5
            pose.leftHand = (-8, 1)
            pose.rightHand = (6, 1)
        }
        if hidesEyes { pose.eyes = .hidden }

        let anchor = body.draw(pose)
        drawDust()
        if !isStandingUp { drawStars(aroundHead: anchor) }
        drawFallingCloth(head: anchor)
    }

    private func drawDust() {
        let amount = progress(time, from: 0, to: 0.7)
        let colors: [UInt32] = [0xD9CBB8, 0xBFAE98, 0xEFE6D8]
        for x in [26.0, 60] {
            canvas.burst(x, PixelCanvas.ground - 5, amount: amount, radius: 22, count: 12, colors: colors)
        }
    }

    private func drawStars(aroundHead head: BodyAnchor) {
        guard time > 0.5 else { return }
        for index in 0..<3 {
            let angle = time * 5 + Double(index) / 3 * 2 * .pi
            let x = head.x + 12 + cos(angle) * 20
            let y = head.top - 17 + sin(angle) * 4
            canvas.sprite([".#.", "###", ".#."], x, y, Palette.gold)
        }
    }

    /// The empty canopy arrives after him, lands on his head, and slides off when he gets up.
    private func drawFallingCloth(head: BodyAnchor) {
        let landing = progress(time, from: 0, to: 0.8)
        let sliding = progress(time, from: Self.standUpTime, to: Self.standUpTime + 0.6)
        let sway = sin(landing * 2 * .pi) * 4
        let x = head.x - 2 + sway + sliding * 26
        let y = mix(26, head.top - 5, landing * landing) + sliding * sliding * 26
        let opacity = 1 - sliding

        let shape: [(inset: Double, width: Double)] = [(9, 12), (5, 21), (2, 27), (0, 31), (0, 32), (1, 30)]
        for (line, row) in shape.enumerated() {
            let color = line == shape.count - 1 ? Palette.parachuteEdge : Palette.parachuteBlue
            canvas.rect(x + row.inset, y + Double(line), row.width, 1, color, opacity)
        }
        canvas.rect(x + 10, y + 1, 10, 3, Palette.cream, opacity)
        // Corners hanging on both sides
        canvas.rect(x - 1, y + 5, 4, 4, Palette.parachuteShade, opacity)
        canvas.rect(x + 28, y + 5, 4, 3, Palette.parachuteShade, opacity)
    }
}

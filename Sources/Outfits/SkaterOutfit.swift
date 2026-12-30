import Foundation

extension Outfit {
    static let skater = Outfit(
        id: "skater", name: "Skater", walkSpeed: 48, wearsSkates: true,
        glide: GlideStyle(brakeDuration: 0.55, trickDuration: 3.2),
        drawWorn: SkaterDrawing.beanie,
        drawActivity: SkaterDrawing.brakeAndSpin,
        drawTravel: SkaterDrawing.glide
    )
}

private enum SkaterDrawing {
    static func beanie(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let wool: UInt32 = 0x3B6FC4
        let woolLight: UInt32 = 0x6A9BEA
        let x = body.x
        let top = body.top
        // Pompom
        canvas.disc(x + 18, top - 13, 3.4, wool)
        canvas.disc(x + 19, top - 14, 1.6, woolLight)
        // Dome and its ribs
        canvas.rows(x, top - 10, [(9, 12), (6, 18), (4, 22), (2, 25), (1, 27), (0, 28), (0, 28)], wool)
        for rib in 0..<6 {
            let isInnerRib = rib > 0 && rib < 5
            canvas.rect(x + 3 + Double(rib) * 4, top - (isInnerRib ? 9 : 7), 2, isInnerRib ? 6 : 4, woolLight)
        }
        // Folded edge
        canvas.rect(x - 2, top - 3, 31, 5, 0x274A90)
        for rib in 0..<8 {
            canvas.rect(x - 1 + Double(rib) * 4, top - 3, 2, 5, woolLight)
        }
    }

    // MARK: Stopping

    static func brakeAndSpin(_ activity: Activity) {
        let time = activity.time
        let isSpinning = time > 0.5 && time < 2.6
        let isBraking = time < 0.5

        if isSpinning {
            let pose = spinPose(time)
            drawSpinTrail(activity.canvas, height: pose.lift, time: time)
            _ = activity.drawBody(pose)
        } else {
            var pose = Pose()
            pose.leftHand = (-5, -2)
            pose.rightHand = (3, -2)
            pose.squash = isBraking ? 3 : 0
            pose.legSwing = isBraking ? 2 : 0
            _ = activity.drawBody(pose)
        }
        activity.canvas.burst(56, PixelCanvas.ground - 3, amount: progress(time, from: 0, to: 0.6),
                              radius: 24, count: 18, colors: Palette.snow)
    }

    /// The face slides around the body to suggest the rotation, and disappears when he turns his back.
    private static func spinPose(_ time: Double) -> Pose {
        let quarterTurn = frame(time, rate: 14) % 4
        var pose = Pose()
        pose.gaze = [0, 4, 0, -4][quarterTurn]
        pose.eyes = quarterTurn == 2 ? .hidden : .happy
        pose.leftHand = (-1, -10)
        pose.rightHand = (-1, -10)
        pose.lift = arc(progress(time, from: 0.8, to: 2.3)) * 14
        return pose
    }

    private static func drawSpinTrail(_ canvas: PixelCanvas, height: Double, time: Double) {
        for index in 0..<12 {
            let angle = time * 13 + Double(index) * 0.52
            canvas.rect(44 + cos(angle) * 26, PixelCanvas.ground - 5 - height + sin(angle) * 3, 2, 2, 0xCDE6FA, 0.8)
        }
    }

    // MARK: Gliding

    private enum Figure { case legRaised, crouched, jump }

    /// Changes figure every 1.8 seconds while he moves across the screen.
    static func glide(_ activity: Activity) {
        let figureDuration = 1.8
        let figures: [Figure] = [.legRaised, .crouched, .legRaised, .jump]
        let figure = figures[Int(activity.time / figureDuration) % figures.count]
        let pose = glidePose(figure, moment: wrap(activity.time, figureDuration), time: activity.time)

        let canvas = activity.canvas
        let isTouchingIce = pose.lift <= 2
        let strength = pose.backLegRaise > 0.4 ? 0.7 : 1
        if isTouchingIce { drawSpray(canvas, particles: 0..<26, height: 20 * strength, time: activity.time) }
        _ = activity.drawBody(pose)
        if isTouchingIce {
            drawSpray(canvas, particles: 26..<38, height: 4 * strength, time: activity.time)
            drawTrack(canvas)
        }
    }

    private static func glidePose(_ figure: Figure, moment: Double, time: Double) -> Pose {
        let hold = smooth(progress(moment, from: 0.1, to: 0.4)) - smooth(progress(moment, from: 1.35, to: 1.6))
        var pose = Pose()
        pose.gaze = 1.4
        pose.eyes = wrap(time, 5.4) > 3.6 ? .happy : .open

        switch figure {
        case .legRaised:
            pose.backLegRaise = hold
            pose.leftHand = (-5, 1 - hold * 5)
            pose.rightHand = (3, 1 - hold * 4)
            pose.squash = hold < 0.4 ? 2 : 0
        case .crouched:
            pose.leftHand = (-6, 0)
            pose.rightHand = (3, 3)
            pose.squash = hold > 0 ? hold * 5 : 2
        case .jump:
            pose.lift = arc(progress(moment, from: 0.5, to: 1.2)) * 13
            pose.leftHand = (-5, 1 - pose.lift * 0.6)
            pose.rightHand = (3, 1 - pose.lift * 0.6)
            pose.squash = pose.lift < 1 ? 2 : 0
        }
        return pose
    }

    private static let skateX = 48.0

    /// Snow thrown backwards by the skate.
    private static func drawSpray(_ canvas: PixelCanvas, particles: Range<Int>, height: Double, time: Double) {
        for index in particles {
            let life = wrap(time * (1.7 + pseudoRandom(index, 3)) + pseudoRandom(index, 4), 1)
            let peak = height * (0.3 + 0.7 * pseudoRandom(index, 5))
            let x = skateX - life * (14 + pseudoRandom(index, 6) * 32)
            let y = PixelCanvas.ground - 2 - arc(life) * peak
            canvas.rect(x, y, flakeSize(index, life), flakeSize(index, life),
                        Palette.snow[index % Palette.snow.count], 1 - life * life)
        }
    }

    private static func flakeSize(_ index: Int, _ life: Double) -> Double {
        if life < 0.5 && index % 3 == 0 { return 3 }
        return index % 2 == 0 ? 2 : 1
    }

    private static func drawTrack(_ canvas: PixelCanvas) {
        for index in 0..<6 {
            let distance = Double(index)
            let isNear = index < 3
            canvas.rect(skateX - 6 - distance * 7, PixelCanvas.ground - (isNear ? 2 : 1), 8, isNear ? 2 : 1,
                        index % 2 == 0 ? Palette.white : 0xCFE6F8, 1 - distance / 7)
        }
    }
}

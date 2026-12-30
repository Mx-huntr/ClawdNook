import Foundation

extension Outfit {
    static let builder = Outfit(
        id: "builder", name: "Builder", walkSpeed: 13,
        drawWorn: BuilderDrawing.hardHatAndVest,
        drawActivity: BuilderDrawing.hammerNail
    )
}

private enum BuilderDrawing {
    static func hardHatAndVest(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        drawVest(canvas, x: body.x, y: body.top + 12)
        drawHardHat(canvas, x: body.x, top: body.top)
    }

    private static func drawHardHat(_ canvas: PixelCanvas, x: Double, top: Double) {
        let yellow: UInt32 = 0xFFC62E
        let yellowShade: UInt32 = 0xD9961A
        // Shell
        canvas.rows(x, top - 9, [(9, 10), (6, 16), (4, 20), (3, 22), (2, 24), (1, 26), (1, 26)], yellow)
        canvas.rows(x, top - 9, [(9, 2), (6, 3), (4, 3), (3, 3), (2, 3), (1, 3), (1, 3)], yellowShade)
        // Ridge on top
        canvas.rect(x + 12, top - 10, 5, 8, 0xFFE07A)
        canvas.rect(x + 17, top - 9, 1, 7, yellowShade)
        // Brim, longer in front
        canvas.rect(x - 2, top - 2, 35, 2, yellow)
        canvas.rect(x - 2, top, 35, 1, yellowShade)
    }

    /// Two panels with a reflective stripe, open in the middle.
    private static func drawVest(_ canvas: PixelCanvas, x: Double, y: Double) {
        for panelX in [x, x + 18] {
            canvas.rect(panelX, y, 10, 7, 0xC9E23C)
            canvas.rect(panelX, y + 3, 10, 2, 0xF2F4F7)
        }
    }

    // MARK: Hammering

    private static let hitCount = 3
    private static let secondsPerHit = 0.75
    private static let nailX = 77.0
    private static let woodTop = PixelCanvas.ground - 13

    /// Three hits push the nail in, then he is proud of his work.
    static func hammerNail(_ activity: Activity) {
        let canvas = activity.canvas
        let cycle = wrap(activity.time, 5)
        let hammeringDuration = Double(hitCount) * secondsPerHit
        let isHammering = cycle < hammeringDuration

        let hitMoment = wrap(cycle, secondsPerHit) / secondsPerHit
        let isTouchingNail = isHammering && hitMoment > 0.6
        let finishedHits = isHammering ? Int(cycle / secondsPerHit) + (isTouchingNail ? 1 : 0) : hitCount
        let nailTop = woodTop - 8 + Double(finishedHits) * 2

        var pose = Pose.breathing(activity.time)
        // 0 = hammer on the nail, 1 = hammer raised.
        var raise = 1.0
        if isHammering {
            raise = isTouchingNail ? 0 : smooth(min(1, hitMoment / 0.35))
            pose.eyes = .focused
            pose.gaze = 1
            pose.squash = isTouchingNail ? 2 : 0
        } else {
            pose.eyes = .happy
            pose.lift = cycle < hammeringDuration + 1.2 ? abs(sin((cycle - hammeringDuration) * .pi / 0.6)) * 5 : 0
        }
        let shoulderY = PixelCanvas.ground - 16 + pose.squash
        pose.rightHand = (4, mix(nailTop - 5 - shoulderY, -9, raise))

        drawWood(canvas)
        drawNail(canvas, top: nailTop)
        let body = activity.drawBody(pose)
        drawHammer(canvas, hand: body.rightHand, raise: raise)
        if isTouchingNail {
            canvas.burst(nailX, nailTop, amount: progress(hitMoment, from: 0.6, to: 1), radius: 11, count: 8,
                         colors: [0xFFD34E, 0xFF9A2E])
        }
    }

    private static func drawWood(_ canvas: PixelCanvas) {
        let wood: UInt32 = 0xD39A5A
        let woodShade: UInt32 = 0xA06C38
        // Beam
        canvas.rect(65, woodTop, 23, 5, wood)
        canvas.rect(65, woodTop + 4, 23, 1, woodShade)
        canvas.rect(69, woodTop + 2, 6, 1, woodShade)
        // Legs
        canvas.rect(67, woodTop + 5, 4, 8, woodShade)
        canvas.rect(82, woodTop + 5, 4, 8, woodShade)
    }

    private static func drawNail(_ canvas: PixelCanvas, top: Double) {
        canvas.rect(nailX - 1, top, 4, 1, 0xC5CAD6)
        canvas.rect(nailX, top + 1, 2, max(0, woodTop - top - 1), 0x8E95A6)
    }

    /// The handle turns around the hand: horizontal when it hits, almost vertical when raised.
    private static func drawHammer(_ canvas: PixelCanvas, hand: (x: Double, y: Double), raise: Double) {
        let angle = -raise * 1.4
        let direction = (x: cos(angle), y: sin(angle))
        let grip = (hand.x + 2, hand.y + 1)
        let end = (grip.0 + direction.x * 14, grip.1 + direction.y * 14)
        canvas.line(from: grip, to: end, 0x9A6233, thickness: 2)

        // The head is perpendicular to the handle.
        let side = (x: -direction.y * 3, y: direction.x * 3)
        canvas.line(from: (end.0 - side.x, end.1 - side.y), to: (end.0 + side.x, end.1 + side.y), 0x5C6272, thickness: 4)
        canvas.rect(hand.x, hand.y, 5, 5, Palette.body)
    }
}

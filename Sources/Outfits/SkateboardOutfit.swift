import Foundation

extension Outfit {
    static let skateboard = Outfit(
        id: "skateboard", name: "Skateboard", walkSpeed: 44,
        glide: GlideStyle(brakeDuration: 0.55, trickDuration: 3.4),
        drawWorn: SkateboardDrawing.backwardsCap,
        drawActivity: SkateboardDrawing.brakeAndKickflip,
        drawTravel: SkateboardDrawing.ride,
        drawHop: SkateboardDrawing.hop
    )
}

private enum SkateboardDrawing {
    /// Height of the deck: Clawd's feet rest on it.
    private static let deckHeight = 6.0
    private static let boardCenterX = 44.0

    static func backwardsCap(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let red: UInt32 = 0xD23B45
        let redShade: UInt32 = 0x9C2833
        let x = body.x
        let top = body.top
        // Crown
        canvas.rows(x, top - 7, [(8, 13), (5, 19), (3, 23), (1, 26), (0, 28), (0, 28), (-1, 29), (-1, 29)], red)
        canvas.rows(x, top - 7, [(8, 3), (5, 3), (3, 3), (1, 3), (0, 2), (0, 2), (-1, 2), (-1, 2)], redShade)
        canvas.rect(x + 12, top - 8, 4, 1, redShade)
        // Visor, pointing backwards
        canvas.rect(x - 10, top - 1, 11, 2, red)
        canvas.rect(x - 10, top + 1, 11, 1, redShade)
        // Opening on the forehead, with its strap
        canvas.rows(x, top - 3, [(14, 8), (13, 10)], Palette.body)
        canvas.rect(x + 13, top - 1, 10, 1, Palette.white)
    }

    // MARK: Riding

    private enum Figure { case push, cruise, ollie }

    /// Changes figure every 1.6 seconds while he rolls across the screen.
    static func ride(_ activity: Activity) {
        let figureDuration = 1.6
        let figures: [Figure] = [.push, .cruise, .push, .ollie]
        let figure = figures[Int(activity.time / figureDuration) % figures.count]
        let moment = wrap(activity.time, figureDuration)

        switch figure {
        case .push: drawPush(activity, moment: moment)
        case .cruise: drawCruise(activity)
        case .ollie: drawOllie(activity, amount: progress(moment, from: 0.4, to: 1.2))
        }
    }

    /// The back leg pushes twice on the ground.
    private static func drawPush(_ activity: Activity, moment: Double) {
        let push = max(0, sin(moment * 2 * .pi / 0.8))
        var pose = ridingPose()
        pose.backLegRaise = push * 0.8
        pose.squash = 1 + push
        pose.leftHand = (-4, 1 - push * 4)
        pose.rightHand = (3, push * 2)
        drawBoard(activity.canvas, lift: 0, time: activity.time)
        _ = activity.drawBody(pose)
        drawSpeedLines(activity.canvas, time: activity.time)
    }

    private static func drawCruise(_ activity: Activity) {
        let balance = sin(activity.time * 5)
        var pose = ridingPose()
        pose.eyes = .happy
        pose.squash = 3
        pose.leftHand = (-6, -2 + balance * 2)
        pose.rightHand = (4, -2 - balance * 2)
        drawBoard(activity.canvas, lift: 0, time: activity.time)
        _ = activity.drawBody(pose)
        drawSpeedLines(activity.canvas, time: activity.time)
    }

    /// Jumps with the board under his feet: nose up first, then level again.
    private static func drawOllie(_ activity: Activity, amount: Double) {
        let height = arc(amount) * 18
        let isInTheAir = height > 0.5
        var pose = ridingPose()
        pose.lift += height
        pose.squash = isInTheAir ? 2 : 3
        pose.leftHand = (-5, 1 - height * 0.5)
        pose.rightHand = (3, 1 - height * 0.5)
        if isInTheAir { pose.eyes = .happy }
        drawBoard(activity.canvas, lift: height, tilt: amount < 0.5 ? arc(amount * 2) * 5 : 0, time: activity.time)
        _ = activity.drawBody(pose)
    }

    /// Crossing an edge of the Dock: the window follows the jump, so the board just stays under him.
    static func hop(_ activity: Activity) {
        var pose = ridingPose()
        pose.eyes = .happy
        pose.squash = 2
        pose.leftHand = (-5, -7)
        pose.rightHand = (3, -7)
        drawBoard(activity.canvas, lift: 0, tilt: 3, time: activity.time)
        _ = activity.drawBody(pose)
    }

    private static func ridingPose() -> Pose {
        var pose = Pose()
        pose.gaze = 1.2
        pose.lift = deckHeight
        return pose
    }

    // MARK: Stopping

    /// Brakes on the tail, then does a kickflip every 3 seconds.
    static func brakeAndKickflip(_ activity: Activity) {
        let brakeDuration = 0.5
        guard activity.time > brakeDuration else {
            drawBrake(activity, amount: activity.time / brakeDuration)
            return
        }
        let moment = wrap(activity.time - brakeDuration, 3)
        drawKickflip(activity, amount: progress(moment, from: 0.4, to: 1.5))
    }

    private static func drawBrake(_ activity: Activity, amount: Double) {
        var pose = ridingPose()
        pose.squash = 4
        pose.leftHand = (-6, -1)
        pose.rightHand = (3, -4)
        drawBoard(activity.canvas, lift: 0, tilt: (1 - amount) * 4, time: 0)
        _ = activity.drawBody(pose)
        activity.canvas.burst(24, PixelCanvas.ground - 3, amount: amount, radius: 14, count: 10,
                              colors: [0xFFD34E, 0xFF9A2E])
    }

    private static func drawKickflip(_ activity: Activity, amount: Double) {
        let height = arc(amount)
        let isInTheAir = amount > 0 && amount < 1
        var pose = Pose.breathing(activity.time)
        pose.lift = deckHeight + height * 24
        if isInTheAir {
            pose.squash = 3
            pose.eyes = .happy
            pose.leftHand = (-5, 1 - height * 9)
            pose.rightHand = (3, 1 - height * 9)
            drawSpinningBoard(activity.canvas, lift: height * 15, turn: amount)
        } else {
            let hasLanded = amount >= 1
            if hasLanded {
                pose.eyes = .happy
                pose.rightHand = (3, -8)
            }
            drawBoard(activity.canvas, lift: 0, time: 0)
        }
        _ = activity.drawBody(pose)
    }

    // MARK: Board

    /// `tilt` raises the nose by that many pixels and lowers the tail.
    private static func drawBoard(_ canvas: PixelCanvas, lift: Double, tilt: Double = 0, time: Double) {
        let grip: UInt32 = 0x3A3A44
        let wood: UInt32 = 0xE0A45C
        let bottom = PixelCanvas.ground - lift
        let halfLength = 21

        for column in -halfLength...halfLength {
            let position = Double(column) / Double(halfLength)
            let raisedEnd: Double = abs(column) > 18 ? 2 : abs(column) > 16 ? 1 : 0
            // The board pivots on its back wheels, so the tail never goes through the ground.
            let slope = max(-1, (position + 0.5) * tilt / 1.5)
            let y = bottom - deckHeight - raisedEnd - slope
            canvas.rect(boardCenterX + Double(column), y, 1, 1, grip)
            canvas.rect(boardCenterX + Double(column), y + 1, 1, 1, wood)
        }
        drawWheel(canvas, x: boardCenterX - 14, bottom: bottom, time: time)
        drawWheel(canvas, x: boardCenterX + 10, bottom: bottom - tilt * 0.8, time: time)
    }

    private static func drawWheel(_ canvas: PixelCanvas, x: Double, bottom: Double, time: Double) {
        canvas.rect(x + 1, bottom - 4, 2, 1, Palette.metal)
        canvas.rect(x, bottom - 3, 4, 3, 0x57C7E2)
        // A light spot jumps around to show that the wheel turns.
        let spot = frame(time, rate: 12) % 2
        canvas.rect(x + 1 + Double(spot), bottom - 2, 1, 1, Palette.white)
    }

    /// Turns once around its length: top, side, bottom, side.
    private static func drawSpinningBoard(_ canvas: PixelCanvas, lift: Double, turn: Double) {
        let y = PixelCanvas.ground - deckHeight - lift
        let left = boardCenterX - 21
        switch frame(turn, rate: 8) % 4 {
        case 0:
            canvas.rect(left, y, 43, 2, 0x3A3A44)
        case 1:
            canvas.rect(left, y - 2, 43, 6, 0x3A3A44)
        case 2:
            canvas.rect(left, y, 43, 2, 0xE0A45C)
            canvas.rect(left + 7, y - 3, 4, 3, 0x57C7E2)
            canvas.rect(left + 31, y - 3, 4, 3, 0x57C7E2)
        default:
            canvas.rect(left, y - 2, 43, 6, 0xE0A45C)
            canvas.rect(left + 14, y, 15, 2, 0xD23B45)
            canvas.rect(left + 7, y - 1, 4, 4, 0x57C7E2)
            canvas.rect(left + 31, y - 1, 4, 4, 0x57C7E2)
        }
    }

    private static func drawSpeedLines(_ canvas: PixelCanvas, time: Double) {
        for index in 0..<4 {
            let life = wrap(time * 1.8 + pseudoRandom(index, 1), 1)
            let y = PixelCanvas.ground - 8 - Double(index) * 6
            canvas.rect(18 - life * 16, y, 7, 1, 0xC9CED8, 1 - life)
        }
    }
}

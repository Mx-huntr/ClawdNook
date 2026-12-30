import Foundation

extension Outfit {
    /// Instead of walking, this one jumps again from the top of the screen.
    static let parachute = Outfit(
        id: "parachute", name: "Parachute",
        drawWorn: ParachuteDrawing.pilotCap,
        drawActivity: ParachuteDrawing.celebrateLanding
    )
}

private enum ParachuteDrawing {
    static func pilotCap(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let x = body.x
        let top = body.top
        canvas.rows(x, top - 5, [(6, 16), (3, 22), (1, 26), (0, 28), (-1, 30)], 0x6B4A35)
        canvas.rect(x - 2, top, 31, 2, 0x4E3425)
        canvas.rect(x - 2, top - 2, 31, 2, 0x2A2A2E)
        drawGoggle(canvas, x: x + 4, y: top - 4)
        drawGoggle(canvas, x: x + 16, y: top - 4)
    }

    private static func drawGoggle(_ canvas: PixelCanvas, x: Double, y: Double) {
        canvas.rect(x, y, 9, 6, 0xC9A24A)
        canvas.rect(x + 1, y + 1, 7, 4, 0x8FD8F2)
        canvas.rect(x + 2, y + 1, 2, 2, Palette.white)
    }

    static func celebrateLanding(_ activity: Activity) {
        let time = activity.time
        var pose = Pose.breathing(time)
        pose.eyes = .happy
        if time < 2.5 {
            pose.lift = abs(sin(time * 7)) * 5
            pose.leftHand = (-4, -7)
            pose.rightHand = (2, -7)
        } else if wrap(time, 6) > 4 {
            pose.gaze = 0
            pose.rightHand = (3, -9 + sin(time * 14) * 2)
        }
        let body = activity.drawBody(pose)
        drawFoldedCanopy(activity.canvas, x: body.x + 34, puff: sin(time * 2) > 0 ? 1 : 0)
    }

    private static func drawFoldedCanopy(_ canvas: PixelCanvas, x: Double, puff: Double) {
        let ground = PixelCanvas.ground
        let shape: [(Double, Double)] = [(6, 6), (3, 13), (1, 17), (0, 19), (0, 20), (0, 20), (0, 20), (0, 20)]
        canvas.rows(x, ground - 7 - puff, shape, Palette.parachuteBlue)
        canvas.rect(x + 6, ground - 5, 7, 3, Palette.cream)
        canvas.rect(x, ground - 1, 20, 1, Palette.parachuteEdge)
    }
}

import Foundation

extension Outfit {
    static let gym = Outfit(
        id: "gym", name: "Gym", walkSpeed: 24, hidesEyes: true,
        drawWorn: GymDrawing.headbandAndSunglasses,
        drawActivity: GymDrawing.liftWeights
    )
}

private enum GymDrawing {
    private static let cloth: UInt32 = 0xFBF3E8
    private static let clothShade: UInt32 = 0xD8C8B4

    static func headbandAndSunglasses(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        drawHeadband(canvas, body, flutter: sin(time * 5) > 0 ? 1 : 0)
        drawSunglasses(canvas, body)
    }

    private static func drawHeadband(_ canvas: PixelCanvas, _ body: BodyAnchor, flutter: Double) {
        let x = body.x
        let top = body.top
        canvas.rect(x - 3, top + 1, 3, 4, clothShade)
        canvas.rect(x, top + 1, 28, 4, cloth)
        canvas.rect(x, top + 4, 28, 1, clothShade)
        canvas.sprite(["#.#.#", ".###.", "#####", ".###.", "#.#.#"], x + 12, top, 0xE0622F)
        // Knot
        canvas.rect(x + 28, top + 1, 3, 3, clothShade)
        canvas.rect(x + 30, top - 3 + flutter, 6, 4, cloth)
        canvas.rect(x + 30, top + 3 - flutter, 6, 4, cloth)
        canvas.rect(x + 32, top - 2 + flutter, 2, 2, clothShade)
        canvas.rect(x + 32, top + 4 - flutter, 2, 2, clothShade)
    }

    private static func drawSunglasses(_ canvas: PixelCanvas, _ body: BodyAnchor) {
        let x = body.x
        let y = body.top + 6
        canvas.rect(x - 3, y, 27, 1, Palette.ink)
        for lensX in [x + 3, x + 16] {
            canvas.rect(lensX, y, 8, 5, Palette.ink)
            canvas.rect(lensX + 1, y + 1, 2, 1, Palette.metal)
        }
    }

    /// Lifts for 9 seconds, then shows off for 5.
    static func liftWeights(_ activity: Activity) {
        let canvas = activity.canvas
        let time = activity.time
        let cycle = wrap(time, 14)
        let isLifting = cycle < 9
        let effort = isLifting ? 0.5 - 0.5 * cos(cycle * 2 * .pi / 1.5) : 0

        var pose = Pose()
        pose.eyes = .hidden
        pose.squash = effort > 0.6 ? 0 : 1
        if isLifting {
            pose.leftHand = (-12, 4 - effort * 17)
        } else {
            pose.lift = abs(sin(time * 6)) * 3
            pose.leftHand = (-4, -6)
            pose.rightHand = (2, -6 + sin(time * 9))
        }

        drawDumbbell(canvas, x: 66, y: PixelCanvas.ground - 12)
        let body = activity.drawBody(pose)
        drawTowel(canvas, x: body.x + 3, y: body.top + 12)
        drawTowel(canvas, x: body.x + 20, y: body.top + 12)
        if isLifting {
            drawDumbbell(canvas, x: body.leftHand.x - 8, y: body.leftHand.y - 3)
            canvas.rect(body.leftHand.x, body.leftHand.y, 5, 5, Palette.body)
        } else {
            drawDumbbell(canvas, x: 2, y: PixelCanvas.ground - 12)
        }
        drawSweat(canvas, body, time: time)
        if effort > 0.8 { drawEffortMarks(canvas, x: body.leftHand.x, y: body.leftHand.y - 8) }
    }

    private static func drawDumbbell(_ canvas: PixelCanvas, x: Double, y: Double) {
        let plate: UInt32 = 0x5A5058
        let plateShade: UInt32 = 0x3C343A
        canvas.rect(x + 5, y + 4, 10, 3, plateShade)
        for plateX in [x, x + 14] {
            canvas.rect(plateX, y, 6, 11, plate)
            canvas.rect(plateX + 1, y - 1, 4, 13, plate)
            canvas.rect(plateX + 1, y, 2, 10, 0x7C7078)
            canvas.rect(plateX + 5, y + 1, 1, 10, plateShade)
        }
    }

    private static func drawTowel(_ canvas: PixelCanvas, x: Double, y: Double) {
        canvas.rect(x, y, 5, 9, cloth)
        canvas.rect(x, y + 8, 5, 1, clothShade)
    }

    private static func drawSweat(_ canvas: PixelCanvas, _ body: BodyAnchor, time: Double) {
        for index in 0..<3 {
            let fall = wrap(time * 0.7 + Double(index) / 3, 1)
            canvas.rect(body.x + 13 + Double(index) * 5, body.top + 7 + fall * 10, 1, 2, 0xE8F6FF, 1 - fall)
        }
    }

    private static func drawEffortMarks(_ canvas: PixelCanvas, x: Double, y: Double) {
        let orange: UInt32 = 0xFBA13B
        canvas.rect(x + 2, y - 4, 2, 4, orange)
        canvas.line(from: (x - 4, y - 3), to: (x - 2, y), orange, thickness: 2)
        canvas.line(from: (x + 10, y - 3), to: (x + 8, y), orange, thickness: 2)
    }
}

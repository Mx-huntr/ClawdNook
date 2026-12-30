import Foundation

extension Outfit {
    static let chef = Outfit(id: "chef", name: "Chef", drawWorn: ChefDrawing.hat, drawActivity: ChefDrawing.flipPancake)
}

private enum ChefDrawing {
    private static let batter: UInt32 = 0xF2C06A
    private static let batterCooked: UInt32 = 0xC98838

    static func hat(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let cloth: UInt32 = 0xF6F0EA
        let clothShade: UInt32 = 0xD9CEC6
        let x = body.x
        let top = body.top
        // Puffy top
        let puff: [(Double, Double)] = [(10, 8), (5, 18), (2, 24), (1, 27), (0, 28), (0, 28), (1, 27), (3, 23)]
        let puffShade: [(Double, Double)] = [(10, 1), (5, 3), (2, 3), (1, 3), (0, 3), (0, 4), (1, 5), (3, 5)]
        canvas.rows(x, top - 14, puff, cloth)
        canvas.rows(x, top - 14, puffShade, clothShade)
        canvas.rect(x + 12, top - 12, 1, 3, clothShade)
        canvas.rect(x + 20, top - 11, 1, 3, clothShade)
        // Band
        canvas.rect(x + 3, top - 6, 22, 6, cloth)
        canvas.rect(x + 3, top - 6, 22, 1, clothShade)
        canvas.rect(x + 3, top - 6, 3, 6, clothShade)
        for fold in 0..<4 {
            canvas.rect(x + 9 + Double(fold) * 4, top - 4, 1, 3, clothShade)
        }
    }

    static func flipPancake(_ activity: Activity) {
        let canvas = activity.canvas
        let cycle = wrap(activity.time, 3)
        let isInTheAir = cycle > 1 && cycle < 2.2

        var pose = Pose.breathing(activity.time)
        pose.eyes = cycle > 2.2 && cycle < 2.8 ? .happy : .focused
        pose.gaze = 0.8
        pose.rightHand = (3, panHandHeight(cycle))

        let body = activity.drawBody(pose)
        let panX = body.rightHand.x + 5
        let panY = body.rightHand.y + 1
        drawPan(canvas, x: panX, y: panY)
        if isInTheAir {
            drawFlyingPancake(canvas, x: panX + 6, panY: panY, amount: progress(cycle, from: 1, to: 2.2))
        } else {
            canvas.rect(panX + 6, panY - 2, 13, 1, batter)
        }
        drawSparks(canvas, x: panX + 4, y: panY - 4, time: activity.time)
    }

    /// Lowers the pan to gain momentum, then throws it up.
    private static func panHandHeight(_ cycle: Double) -> Double {
        switch cycle {
        case 0.7..<1: return 3
        case 1..<1.25: return -4
        default: return 0
        }
    }

    private static func drawPan(_ canvas: PixelCanvas, x: Double, y: Double) {
        canvas.rect(x - 1, y, 6, 2, 0x17171B)
        canvas.rect(x + 4, y - 1, 17, 2, 0x34343C)
        canvas.rect(x + 5, y + 1, 15, 3, 0x1F1F24)
        canvas.rect(x + 7, y + 4, 11, 1, 0x17171B)
    }

    private static func drawFlyingPancake(_ canvas: PixelCanvas, x: Double, panY: Double, amount: Double) {
        let y = panY - 4 - arc(amount) * 34
        switch frame(amount, rate: 10) % 4 {
        case 0:
            canvas.rect(x, y, 13, 2, batter)
            canvas.rect(x, y + 2, 13, 1, batterCooked)
        case 1:
            canvas.line(from: (x + 2, y - 4), to: (x + 9, y + 4), batter, thickness: 2)
        case 2:
            canvas.rect(x, y, 13, 2, batterCooked)
            canvas.rect(x, y + 2, 13, 1, batter)
        default:
            canvas.line(from: (x + 2, y + 4), to: (x + 9, y - 4), batter, thickness: 2)
        }
    }

    private static func drawSparks(_ canvas: PixelCanvas, x: Double, y: Double, time: Double) {
        for index in 0..<5 {
            let rise = wrap(time * 0.9 + pseudoRandom(index, 3), 1)
            canvas.rect(x + pseudoRandom(index, 1) * 15, y - rise * 13, 2, 2, 0xFBB93B, 1 - rise)
        }
    }
}

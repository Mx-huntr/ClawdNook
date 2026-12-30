import Foundation

extension Outfit {
    static let rain = Outfit(id: "rain", name: "Rain", drawActivity: RainDrawing.standInTheRain)
}

private enum RainDrawing {
    private static let water: UInt32 = 0x5FA3DC
    private static let umbrellaRadius = 26.0

    static func standInTheRain(_ activity: Activity) {
        let canvas = activity.canvas
        let time = activity.time
        let cycle = wrap(time, 8)

        var pose = Pose.breathing(time)
        pose.rightHand = (1, -3)
        if cycle > 5 && cycle < 6.6 {
            pose.eyes = .happy
            pose.lift = abs(sin((cycle - 5) * .pi / 0.8)) * 8
        }

        let body = activity.drawBody(pose)
        let umbrellaX = body.x + 16
        let umbrellaY = body.top - 26
        drawRain(canvas, umbrellaX: umbrellaX, umbrellaY: umbrellaY, time: time)
        drawSplashes(canvas, time: time)
        drawUmbrella(canvas, x: umbrellaX, y: umbrellaY, hand: body.rightHand)
    }

    /// Drops are skipped under the umbrella, so Clawd stays dry.
    private static func drawRain(_ canvas: PixelCanvas, umbrellaX: Double, umbrellaY: Double, time: Double) {
        for index in 0..<26 {
            let x = pseudoRandom(index, 1) * 88
            let speed = 70 + pseudoRandom(index, 3) * 20
            let y = wrap(pseudoRandom(index, 2) * 90 + time * speed, 90)
            let isSheltered = y > umbrellaY + 4 && abs(x - umbrellaX) < umbrellaRadius + 1
            if !isSheltered { canvas.rect(x, y, 1, 4, water, 0.85) }
        }
    }

    private static func drawSplashes(_ canvas: PixelCanvas, time: Double) {
        for index in 0..<5 {
            let growth = wrap(time * 1.6 + pseudoRandom(index, 6), 1)
            let x = index % 2 == 0 ? pseudoRandom(index, 7) * 14 : 74 + pseudoRandom(index, 7) * 12
            canvas.rect(x - growth * 3, PixelCanvas.ground - 1, 2 + growth * 6, 1, water, 1 - growth)
        }
    }

    private static func drawUmbrella(_ canvas: PixelCanvas, x: Double, y: Double, hand: (x: Double, y: Double)) {
        canvas.rect(hand.x + 2, y + 10, 1, hand.y - y - 8, Palette.metal)
        for line in 0..<12 {
            let heightRatio = 1 - Double(line + 1) / 12.5
            let halfWidth = (umbrellaRadius * sqrt(1 - heightRatio * heightRatio)).rounded()
            for column in 0..<Int(halfWidth * 2) {
                let panel = Int(Double(column) / (halfWidth * 2) * 6)
                canvas.dot(x - halfWidth + Double(column), y + Double(line), panel % 2 == 0 ? 0xF7C530 : 0xE39A1C)
            }
        }
        for tip in 0..<6 {
            canvas.rect(x - umbrellaRadius + Double(tip) * 8.8 + 3, y + 11, 3, 1, 0xB87410)
        }
        canvas.rect(x, y - 3, 1, 3, Palette.metal)
        canvas.rect(hand.x, hand.y, 5, 5, Palette.body)
    }
}

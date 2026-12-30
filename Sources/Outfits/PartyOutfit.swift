import Foundation

extension Outfit {
    static let party = Outfit(id: "party", name: "Party", drawWorn: PartyDrawing.hat, drawActivity: PartyDrawing.celebrate)
}

private enum PartyDrawing {
    private static let fireworkColors: [[UInt32]] = [
        [0xFFC02E, 0xFF8A3D], [0xF0508A, 0xFF9CC0], [0x38AEE8, 0x9BDDF8], [0x62C04A, 0xB4E89A],
    ]

    static func hat(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let centerX = body.x + 14
        for line in 0..<15 {
            let halfWidth = 1 + Double(line) * 0.55
            for column in 0..<Int(halfWidth * 2) {
                let isStripe = (column + line * 2) % 10 < 4
                canvas.dot(centerX - halfWidth + Double(column), body.top - 15 + Double(line), isStripe ? 0x57C7E2 : 0xE2579B)
            }
        }
        canvas.sprite(["..#..", ".###.", "#####", ".###.", "..#.."], centerX - 3, body.top - 19, Palette.gold)
    }

    static func celebrate(_ activity: Activity) {
        let time = activity.time
        var pose = Pose()
        pose.eyes = wrap(time, 6) > 2 ? .happy : .open
        pose.lift = abs(sin(time * 5)) * 6
        pose.leftHand = (-4, sin(time * 10) > 0 ? -8 : -4)
        pose.rightHand = (3, -7)

        drawFirework(activity.canvas, launcher: 0, time: time)
        drawFirework(activity.canvas, launcher: 1, time: time)
        let body = activity.drawBody(pose)
        drawSparkler(activity.canvas, hand: body.rightHand, time: time)
    }

    /// Each launcher sends a rocket every 2.2 seconds, at a new place and in a new color.
    private static func drawFirework(_ canvas: PixelCanvas, launcher: Int, time: Double) {
        let clock = time / 2.2 + Double(launcher) / 2
        let shot = Int(clock)
        let moment = clock - Double(shot)
        let seed = shot * 2 + launcher
        let x = 14 + pseudoRandom(seed, 11) * 60
        let y = 13 + pseudoRandom(seed, 12) * 14
        let colors = fireworkColors[(shot + launcher) % fireworkColors.count]

        if moment < 0.3 {
            canvas.rect(x, mix(56, y, moment / 0.3), 2, 3, colors[0])
        } else {
            let explosion = (moment - 0.3) / 0.7
            canvas.burst(x, y, amount: explosion, radius: 17, count: 18, colors: colors)
            canvas.burst(x, y, amount: explosion, radius: 9, count: 8, colors: colors)
        }
    }

    private static func drawSparkler(_ canvas: PixelCanvas, hand: (x: Double, y: Double), time: Double) {
        let tipX = hand.x + 7
        canvas.line(from: (hand.x + 3, hand.y), to: (tipX, hand.y - 9), Palette.metal)
        let flicker = frame(time, rate: 12)
        for index in 0..<9 {
            let distance = pseudoRandom(index, flicker) * 7
            let angle = pseudoRandom(index, flicker + 50) * 6.28
            let size: Double = distance < 3 ? 2 : 1
            canvas.rect(tipX + cos(angle) * distance, hand.y - 10 + sin(angle) * distance, size, size,
                        index % 2 == 0 ? Palette.gold : 0xFF9A2E)
        }
    }
}

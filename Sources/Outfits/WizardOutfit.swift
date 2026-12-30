import Foundation

extension Outfit {
    static let wizard = Outfit(id: "wizard", name: "Wizard", drawWorn: WizardDrawing.hat, drawActivity: WizardDrawing.brewPotion)
}

private enum WizardDrawing {
    private static let potion: UInt32 = 0x7BD04A

    static func hat(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let purple: UInt32 = 0x6B3FA0
        let purpleShade: UInt32 = 0x472670
        let x = body.x
        let top = body.top
        // Crooked cone
        let cone: [(Double, Double)] = [
            (18, 6), (16, 9), (14, 9), (13, 8), (12, 9), (11, 11), (10, 13), (9, 14), (8, 15), (7, 17), (6, 18), (5, 19),
        ]
        canvas.rows(x, top - 17, cone, purple)
        canvas.rows(x, top - 17, cone.map { ($0.0, 2) }, purpleShade)
        // Ribbon and buckle
        canvas.rows(x, top - 5, [(4, 21), (4, 21), (3, 23)], 0xF08A24)
        canvas.rect(x + 12, top - 6, 5, 5, 0xFFE07A)
        canvas.rect(x + 13, top - 5, 3, 3, 0xF08A24)
        // Brim
        canvas.rows(x, top - 2, [(-4, 36), (-7, 42), (-6, 40)], purple)
        canvas.rect(x - 5, top + 1, 38, 1, purpleShade)
    }

    static func brewPotion(_ activity: Activity) {
        let time = activity.time
        let cycle = wrap(time, 6)
        let isCasting = cycle > 3.4 && cycle < 5

        var pose = Pose.breathing(time)
        pose.gaze = 0.8
        pose.rightHand = (3, isCasting ? -8 : -1 + sin(time * 4))
        if isCasting { pose.eyes = .happy }

        let body = activity.drawBody(pose)
        drawCauldron(activity.canvas, x: 66, time: time)
        drawWand(activity.canvas, hand: body.rightHand, isCasting: isCasting)
    }

    private static func drawCauldron(_ canvas: PixelCanvas, x: Double, time: Double) {
        let iron: UInt32 = 0x35313C
        let ground = PixelCanvas.ground
        let bowl: [(Double, Double)] = [(3, 14), (1, 18), (0, 20), (0, 20), (0, 20), (0, 20), (0, 20), (1, 18), (2, 16), (4, 12)]
        canvas.rect(x + 2, ground - 15, 16, 2, 0x55505E)
        canvas.rows(x, ground - 13, bowl, iron)
        canvas.rect(x + 3, ground - 14, 14, 1, potion)
        canvas.rect(x + 2, ground - 9, 2, 4, 0x5E586A)
        canvas.rect(x + 3, ground - 3, 3, 3, iron)
        canvas.rect(x + 14, ground - 3, 3, 3, iron)

        for index in 0..<5 {
            let rise = wrap(time * 0.7 + Double(index) / 5, 1)
            let size: Double = index % 2 == 0 ? 3 : 2
            canvas.rect(x + 4 + pseudoRandom(index, 1) * 11 + sin(rise * 7), ground - 16 - rise * 18, size, size, potion, 1 - rise)
        }
    }

    private static func drawWand(_ canvas: PixelCanvas, hand: (x: Double, y: Double), isCasting: Bool) {
        canvas.line(from: (hand.x + 3, hand.y + 1), to: (hand.x + 9, hand.y - 5), 0x6B4327, thickness: 2)
        if isCasting {
            canvas.sprite(["..#..", "..#..", "#####", ".###.", ".#.#."], hand.x + 8, hand.y - 11, Palette.gold)
        }
    }
}

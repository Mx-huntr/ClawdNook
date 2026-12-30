import Foundation

extension Outfit {
    static let breakTime = Outfit(id: "break", name: "Break", drawActivity: BreakDrawing.drinkAndType)
}

/// Coffee in one hand, laptop under the other.
private enum BreakDrawing {
    static func drinkAndType(_ activity: Activity) {
        let time = activity.time
        let cycle = wrap(time, 9)
        // 0 = typing, 1 = drinking.
        let sip = smooth(progress(cycle, from: 6, to: 6.5)) - smooth(progress(cycle, from: 7.8, to: 8.3))

        var pose = Pose.breathing(time)
        pose.eyes = sip > 0.5 ? .closed : .happy
        pose.gaze = 0
        pose.leftHand = (-5 + sip * 2, 1 - sip * 4)
        let typing = sip > 0 ? 0 : Double(frame(time, rate: 9) % 2)
        pose.rightHand = (-1, 3 + typing)

        let body = activity.drawBody(pose)
        drawMug(activity.canvas, x: body.leftHand.x - 11, y: body.leftHand.y - 5, time: time)
        drawLaptop(activity.canvas, x: body.x + 13, time: time)
    }

    private static func drawMug(_ canvas: PixelCanvas, x: Double, y: Double, time: Double) {
        let china: UInt32 = 0xFDE9CF
        let shade: UInt32 = 0xDDB483
        let coffee: UInt32 = 0x3E2219

        canvas.rect(x + 1, y, 11, 1, china)
        canvas.rect(x, y + 1, 13, 11, china)
        canvas.rect(x + 1, y + 12, 11, 1, shade)
        canvas.rect(x, y + 1, 2, 11, shade)
        canvas.rect(x + 11, y + 3, 2, 9, 0xEFCFA5)
        canvas.rect(x + 2, y + 1, 9, 2, coffee)
        canvas.rect(x + 4, y + 3, 5, 1, coffee)
        // Handle
        canvas.rect(x + 13, y + 3, 3, 2, china)
        canvas.rect(x + 13, y + 9, 3, 2, china)

        drawSteam(canvas, x: x + 5, y: y - 3, time: time)
    }

    private static func drawSteam(_ canvas: PixelCanvas, x: Double, y: Double, time: Double) {
        for index in 0..<4 {
            let rise = wrap(time * 0.45 + Double(index) / 4, 1)
            let side: Double = index % 2 == 0 ? -2 : 2
            canvas.rect(x + side + sin(rise * 6) * 1.5, y - rise * 15, 2, 2, 0xF8C48C, 1 - rise)
        }
    }

    private static func drawLaptop(_ canvas: PixelCanvas, x: Double, time: Double) {
        let edge: UInt32 = 0x45454C
        let lid: UInt32 = 0x1F1F24
        let top = PixelCanvas.ground - 16

        for line in 0..<14 {
            let slant = Double((13 - line) / 3)
            canvas.rect(x + 3 + slant, top + Double(line), 24, 1, line == 0 ? edge : lid)
            canvas.rect(x + 3 + slant, top + Double(line), 2, 1, edge)
        }
        canvas.rect(x - 5, PixelCanvas.ground - 2, 30, 2, 0x121216)
        canvas.rect(x - 6, PixelCanvas.ground - 3, 10, 1, edge)

        let logo: UInt32 = frame(time, rate: 1.5) % 4 == 0 ? Palette.white : 0xD6D6DC
        canvas.rect(x + 13, top + 5, 2, 2, logo)
        canvas.rect(x + 17, top + 6, 2, 2, logo)
        canvas.rect(x + 15, top + 8, 2, 2, logo)
    }
}

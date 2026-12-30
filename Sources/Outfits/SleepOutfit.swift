import Foundation

extension Outfit {
    static let sleep = Outfit(
        id: "sleep", name: "Sleep", canRoam: false,
        drawWorn: SleepDrawing.nightcap,
        drawActivity: SleepDrawing.sleepOnPillow
    )
}

private enum SleepDrawing {
    static func nightcap(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let blue: UInt32 = 0x7089C0
        let blueShade: UInt32 = 0x465C94
        let x = body.x
        let top = body.top
        // Dome
        let dome: [(Double, Double)] = [(12, 8), (8, 15), (6, 20), (4, 24), (3, 27), (2, 30), (1, 32), (0, 34), (0, 35), (0, 36)]
        let outline: [(Double, Double)] = [(12, 8), (8, 4), (6, 2), (4, 2), (3, 1), (2, 1), (1, 1), (0, 1), (0, 1), (0, 1)]
        canvas.rows(x, top - 13, dome, blue)
        canvas.rows(x, top - 13, outline, blueShade)
        // Tail falling on the right
        canvas.rows(x, top - 3, [(28, 9), (29, 8), (30, 8), (31, 7), (32, 6)], blueShade)

        for star in [(9.0, -8.0), (18, -10), (24, -6), (15, -5)] {
            drawStar(canvas, x: x + star.0, y: top + star.1)
        }
        drawFur(canvas, x: x, top: top, pompomSway: sin(time * 1.6) > 0 ? 1 : 0)
    }

    private static func drawStar(_ canvas: PixelCanvas, x: Double, y: Double) {
        canvas.rect(x, y, 3, 1, 0xF6F0E4)
        canvas.rect(x + 1, y - 1, 1, 3, 0xF6F0E4)
    }

    private static func drawFur(_ canvas: PixelCanvas, x: Double, top: Double, pompomSway: Double) {
        let fur: UInt32 = 0xF6F0E4
        let furShade: UInt32 = 0xCFC8BC
        canvas.rect(x - 2, top - 3, 31, 5, fur)
        canvas.rect(x - 2, top + 1, 31, 1, furShade)
        canvas.disc(x + 35, top + 4 + pompomSway, 3, fur)
        canvas.rect(x + 33, top + 7 + pompomSway, 5, 1, furShade)
    }

    static func sleepOnPillow(_ activity: Activity) {
        let time = activity.time
        var pose = Pose()
        pose.showsLegs = false
        pose.eyes = .happy
        pose.gaze = 0
        pose.squash = sin(time * 1.6) > 0 ? 4 : 3
        pose.lift = 5
        pose.leftHand = (2, 4)
        pose.rightHand = (0, 5)

        let body = activity.drawBody(pose)
        drawPillow(activity.canvas, x: body.x - 6)
        drawPaw(activity.canvas, x: body.x + 4)
        drawPaw(activity.canvas, x: body.x + 15)
        drawSnores(activity.canvas, x: body.x - 6, y: body.top - 2, time: time)
    }

    private static func drawPillow(_ canvas: PixelCanvas, x: Double) {
        let seam: UInt32 = 0x8598C4
        let cloth: UInt32 = 0xEEF1F8
        let clothShade: UInt32 = 0xB9C6E2
        let ground = PixelCanvas.ground
        let outer: [(Double, Double)] = [(3, 28), (0, 34), (-1, 36), (-2, 38), (-2, 38), (-2, 38), (-2, 38), (-1, 36), (0, 34), (3, 28)]
        let inner: [(Double, Double)] = [(3, 28), (1, 32), (0, 34), (-1, 36), (-1, 36), (0, 34), (1, 32), (3, 28)]
        canvas.rows(x, ground - 10, outer, seam)
        canvas.rows(x, ground - 9, inner, cloth)
        canvas.rows(x, ground - 3, [(1, 32), (3, 28)], clothShade)
        canvas.rect(x + 8, ground - 5, 6, 1, clothShade)
        canvas.rect(x + 20, ground - 5, 4, 1, clothShade)
    }

    private static func drawPaw(_ canvas: PixelCanvas, x: Double) {
        canvas.rect(x, PixelCanvas.ground - 9, 6, 6, Palette.body)
        canvas.rect(x, PixelCanvas.ground - 3, 6, 1, Palette.bodyShade)
    }

    private static func drawSnores(_ canvas: PixelCanvas, x: Double, y: Double, time: Double) {
        let smallZ = ["###", ".#.", "###"]
        let bigZ = ["#####", "...#.", "..#..", ".#...", "#####"]
        for index in 0..<3 {
            let rise = wrap(time * 0.28 + Double(index) / 3, 1)
            let opacity = min(1, (1 - rise) * 2)
            canvas.sprite(rise > 0.35 ? bigZ : smallZ,
                          x - rise * 12 + sin(rise * 8) * 2, y - rise * 32, 0x5872B0, opacity)
        }
    }
}

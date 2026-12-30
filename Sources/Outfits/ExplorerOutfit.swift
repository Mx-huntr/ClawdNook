import Foundation

extension Outfit {
    static let explorer = Outfit(
        id: "explorer", name: "Explorer", walkSpeed: 18,
        drawBehind: ExplorerDrawing.backpack,
        drawWorn: ExplorerDrawing.hat,
        drawActivity: ExplorerDrawing.readMap
    )
}

private enum ExplorerDrawing {
    private static let leather: UInt32 = 0x5E3532

    static func hat(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let straw: UInt32 = 0xFAD4AC
        let strawShade: UInt32 = 0xE9B88C
        let x = body.x
        let top = body.top
        // Crown
        canvas.rows(x, top - 11, [(9, 11), (6, 17), (5, 19), (4, 21), (4, 21)], straw)
        canvas.rows(x, top - 11, [(9, 4), (6, 5), (5, 4), (4, 4), (4, 3)], strawShade)
        // Ribbon
        canvas.rows(x, top - 6, [(3, 23), (3, 23), (2, 25)], 0xBF544C)
        canvas.rows(x, top - 6, [(3, 8), (3, 8), (2, 9)], 0x9A3F3C)
        // Brim
        canvas.rows(x, top - 3, [(-1, 34), (-5, 40), (-7, 41)], straw)
        canvas.rows(x, top, [(-8, 12), (-9, 6)], strawShade)
        canvas.rows(x, top, [(4, 31), (16, 15)], 0xBE7C56)
    }

    static func backpack(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let x = body.x - 14
        let y = body.top + 3
        canvas.rect(x + 1, y, 13, 16, 0x7B4A44)
        canvas.rect(x, y + 2, 1, 12, leather)
        canvas.rect(x + 1, y, 13, 4, 0x935C53)
        canvas.rect(x + 1, y + 4, 13, 1, leather)
        canvas.rect(x + 3, y - 2, 7, 2, leather)
        let star = ["#..#..#", ".#.#.#.", "..###..", "#######", "..###..", ".#.#.#.", "#..#..#"]
        canvas.sprite(star, x + 2, y + 7, Palette.cream)
    }

    /// Studies the map for 5 seconds, then finds the way.
    static func readMap(_ activity: Activity) {
        let canvas = activity.canvas
        let time = activity.time
        let cycle = wrap(time, 8)
        let foundTheWay = cycle > 5

        var pose = Pose.breathing(time)
        pose.leftHand = (-2, 3)
        pose.rightHand = (4, foundTheWay ? 1 : 3)
        if foundTheWay {
            pose.eyes = .happy
            pose.gaze = 0.6
            pose.lift = cycle < 6 ? arc(progress(cycle, from: 5, to: 5.5)) * 6 : 0
        } else {
            pose.gaze = sin(time * 1.3) > 0 ? 1.2 : 0.2
        }

        let body = activity.drawBody(pose)
        drawStrap(canvas, body)
        drawMap(canvas, x: body.x + 14, y: body.top + 12)
        drawPin(canvas, x: body.x + 26, y: body.top + 12 - (foundTheWay ? abs(sin(time * 6)) * 2 : 0))
        canvas.rect(body.rightHand.x, body.rightHand.y, 5, 5, Palette.body)
        if foundTheWay && frame(time, rate: 5) % 2 == 0 { drawIdeaSparks(canvas, body) }
    }

    private static func drawStrap(_ canvas: PixelCanvas, _ body: BodyAnchor) {
        canvas.rect(body.x - 1, body.top + 7, 7, 2, leather)
        canvas.rect(body.x + 5, body.top + 8, 2, 9, leather)
        canvas.rect(body.x - 1, body.top + 16, 7, 2, leather)
    }

    /// The map is folded in the middle, so both halves slant in opposite directions.
    private static func drawMap(_ canvas: PixelCanvas, x: Double, y: Double) {
        let forest: UInt32 = 0xAEB987
        for column in 0..<20 {
            let columnX = x + Double(column)
            let slant = column < 10 ? Double((9 - column) / 3) - 1 : -Double((column - 10) / 2)
            let top = y + slant
            let isFold = column == 9 || column == 10
            canvas.rect(columnX, top, 1, 14, isFold ? 0xE3BD93 : Palette.cream)
            if (2...7).contains(column) {
                canvas.rect(columnX, top + 2, 1, column < 5 ? 5 : 3, forest)
                canvas.rect(columnX, top + 9, 1, 3, forest)
            }
            if (12...18).contains(column) {
                canvas.rect(columnX, top + (column > 15 ? 2 : 8), 1, 4, forest)
            }
        }
    }

    private static func drawPin(_ canvas: PixelCanvas, x: Double, y: Double) {
        canvas.sprite([".###.", "##.##", "#...#", "##.##", ".###.", "..#.."], x, y, 0xD9483C)
    }

    private static func drawIdeaSparks(_ canvas: PixelCanvas, _ body: BodyAnchor) {
        let yellow: UInt32 = 0xFBB03B
        canvas.rect(body.x + 33, body.top - 9, 2, 4, yellow)
        canvas.line(from: (body.x + 37, body.top - 4), to: (body.x + 40, body.top - 7), yellow, thickness: 2)
        canvas.rect(body.x + 39, body.top, 4, 2, yellow)
    }
}

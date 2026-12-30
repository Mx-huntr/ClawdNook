import Foundation

extension Outfit {
    static let music = Outfit(
        id: "music", name: "Music", walkSpeed: 20,
        drawWorn: MusicDrawing.headphones,
        drawActivity: MusicDrawing.dance
    )
}

private enum MusicDrawing {
    static func headphones(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let band: UInt32 = 0x3A3A48
        let cushion: UInt32 = 0x4E7BE8
        let cushionShade: UInt32 = 0x3557AE
        let x = body.x
        let top = body.top
        // Headband, stepping down on both sides
        canvas.rect(x + 3, top - 4, 22, 2, band)
        canvas.rect(x, top - 3, 3, 3, band)
        canvas.rect(x + 25, top - 3, 3, 3, band)
        canvas.rect(x - 3, top - 1, 3, 6, band)
        canvas.rect(x + 28, top - 1, 2, 6, band)
        // Ear cushions
        canvas.rect(x - 6, top + 3, 5, 10, cushion)
        canvas.rect(x - 6, top + 3, 1, 10, cushionShade)
        canvas.rect(x + 28, top + 3, 5, 10, cushion)
        canvas.rect(x + 32, top + 3, 1, 10, cushionShade)
    }

    /// Two moves per second, swinging from one side to the other.
    static func dance(_ activity: Activity) {
        let beatClock = activity.time * 2
        let beat = Int(beatClock)
        let moment = beatClock - Double(beat)
        let leansLeft = beat % 2 == 0

        var pose = Pose()
        pose.shift = sin(beatClock * .pi / 2) * 6
        pose.lift = arc(moment) * 5
        pose.squash = moment > 0.85 || moment < 0.1 ? 2 : 0
        pose.leftHand = leansLeft ? (-4, -9) : (-3, 3)
        pose.rightHand = leansLeft ? (1, 3) : (2, -9)
        pose.gaze = leansLeft ? -1 : 1
        pose.eyes = (beat / 8) % 2 == 0 ? .happy : .open

        _ = activity.drawBody(pose)
        drawNotes(activity.canvas, time: activity.time)
    }

    private static func drawNotes(_ canvas: PixelCanvas, time: Double) {
        let singleNote = ["...##", "...##", "...#.", "...#.", "...#.", ".###.", "####.", ".##.."]
        let doubleNote = [".#######", ".#######", ".#.....#", ".#.....#", ".#.....#", "##....##", "##....##"]
        let colors: [UInt32] = [0xF0508A, 0x38AEE8, 0xFFB52E, 0x62C04A]
        for index in 0..<4 {
            let rise = wrap(time * 0.35 + Double(index) / 4, 1)
            let side: Double = index % 2 == 0 ? 8 : 72
            let x = side + sin(rise * 8 + Double(index)) * 5
            let opacity = min(1, (1 - rise) * 2.5)
            canvas.sprite(index < 2 ? singleNote : doubleNote, x, 62 - rise * 56, colors[index], opacity)
        }
    }
}

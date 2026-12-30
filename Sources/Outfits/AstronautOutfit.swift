import Foundation

extension Outfit {
    static let astronaut = Outfit(
        id: "astronaut", name: "Astronaut", walkSpeed: 16,
        drawBehind: AstronautDrawing.oxygenPack,
        drawWorn: AstronautDrawing.helmet,
        drawActivity: AstronautDrawing.jumpOnTheMoon,
        drawTravel: AstronautDrawing.boundAcrossTheMoon
    )
}

private enum AstronautDrawing {
    static func oxygenPack(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let x = body.x - 10
        let y = body.top + 3
        canvas.rect(x, y, 8, 15, 0xC5CAD6)
        canvas.rect(x, y, 2, 15, 0x8E95A6)
        canvas.rect(x, y + 4, 8, 2, 0xE8504A)
        canvas.rect(x + 2, y + 15, 4, 2, 0x5C6272)
    }

    static func helmet(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let shell: UInt32 = 0xEEF2F8
        let shellShade: UInt32 = 0xAEB8C8
        let x = body.x
        let top = body.top
        // Glass
        canvas.rect(x - 4, top - 4, 36, 18, 0xBFE4FF, 0.22)
        // Shell around it
        canvas.rect(x, top - 7, 28, 2, shell)
        canvas.rect(x - 3, top - 5, 4, 2, shell)
        canvas.rect(x + 27, top - 5, 4, 2, shell)
        canvas.rect(x - 6, top - 3, 2, 14, shellShade)
        canvas.rect(x + 32, top - 3, 2, 14, shell)
        canvas.rect(x - 5, top + 13, 38, 3, shell)
        canvas.rect(x - 5, top + 15, 38, 1, shellShade)
        // Reflections
        canvas.rect(x + 2, top - 3, 8, 2, Palette.white, 0.9)
        canvas.rect(x, top - 1, 2, 4, Palette.white, 0.9)
        // Antenna with a blinking light
        canvas.rect(x + 28, top - 13, 1, 6, shellShade)
        canvas.rect(x + 27, top - 15, 3, 3, frame(time, rate: 2) % 2 == 0 ? 0xFF5D5D : 0x9C3038)
    }

    // MARK: Low gravity

    /// One jump in low gravity: he goes up and comes down very slowly.
    private struct MoonJump {
        let height: Double
        let duration: Double
        /// When he leaves the ground and when he touches it again, in seconds.
        let takeOff: Double
        let landing: Double
    }

    private static let bigJump = MoonJump(height: 32, duration: 3.8, takeOff: 0.4, landing: 3.2)
    private static let bound = MoonJump(height: 15, duration: 1.7, takeOff: 0.15, landing: 1.5)

    static func jumpOnTheMoon(_ activity: Activity) {
        draw(bigJump, activity, gaze: nil)
    }

    /// Moves around in long, slow bounds instead of walking.
    static func boundAcrossTheMoon(_ activity: Activity) {
        draw(bound, activity, gaze: 1)
    }

    private static func draw(_ jump: MoonJump, _ activity: Activity, gaze: Double?) {
        let moment = wrap(activity.time, jump.duration)
        let flight = progress(moment, from: jump.takeOff, to: jump.landing)
        let altitude = arc(flight)

        var pose = Pose()
        pose.gaze = gaze
        pose.lift = altitude * jump.height
        pose.legSwing = altitude * sin(activity.time * 2) * 2
        pose.leftHand = (-3 - altitude * 2, 1 - altitude * 8)
        pose.rightHand = (1 + altitude * 2, 1 - altitude * 8)
        if altitude > 0.5 { pose.eyes = .happy }
        if altitude == 0 { pose.squash = crouch(moment, jump) }

        _ = activity.drawBody(pose)
        let secondsSinceLanding = wrap(moment - jump.landing, jump.duration)
        drawMoonDust(activity.canvas, amount: secondsSinceLanding / 1.2)
    }

    /// Bends down before the jump, and again to absorb the landing.
    private static func crouch(_ moment: Double, _ jump: MoonJump) -> Double {
        if moment < jump.takeOff { return arc(moment / jump.takeOff) * 5 }
        return arc(progress(moment, from: jump.landing, to: jump.duration)) * 4
    }

    /// Dust rolls away on both sides and hangs in the air, because nothing pulls it down quickly.
    private static func drawMoonDust(_ canvas: PixelCanvas, amount: Double) {
        guard amount < 1 else { return }
        let colors: [UInt32] = [0xDADCE4, 0xB9BDCB, 0x9A9FB0]
        for index in 0..<14 {
            let side: Double = index % 2 == 0 ? -1 : 1
            let distance = 12 + smooth(amount) * (6 + pseudoRandom(index, 1) * 18)
            let height = 2 + arc(amount) * pseudoRandom(index, 2) * 9
            let size: Double = index % 3 == 0 ? 3 : 2
            canvas.rect(43 + side * distance, PixelCanvas.ground - height, size, 2, colors[index % colors.count], 1 - amount)
        }
    }
}

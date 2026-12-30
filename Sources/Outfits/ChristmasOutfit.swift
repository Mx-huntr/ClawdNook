import Foundation

extension Outfit {
    static let christmas = Outfit(
        id: "christmas", name: "Christmas",
        drawWorn: ChristmasDrawing.santaHat,
        drawActivity: ChristmasDrawing.openGift
    )
}

private enum ChristmasDrawing {
    static func santaHat(_ canvas: PixelCanvas, _ body: BodyAnchor, _ time: Double) {
        let red: UInt32 = 0xD8383A
        let redShade: UInt32 = 0xA32A30
        let fur: UInt32 = 0xFBF7F0
        let x = body.x
        let top = body.top
        let shape: [(Double, Double)] = [(14, 9), (10, 17), (8, 22), (6, 25), (5, 27), (4, 24), (3, 24), (2, 25), (1, 26), (0, 27), (0, 28)]
        canvas.rows(x, top - 14, shape, red)
        canvas.rows(x, top - 14, shape.enumerated().map { ($1.0, $0 == 0 ? 1 : 2) }, redShade)

        let pompomSway: Double = sin(time * 5) > 0 ? 1 : 0
        canvas.rect(x + 28, top - 9, 4, 4, redShade)
        canvas.disc(x + 31, top - 4 + pompomSway, 3, fur)
        canvas.rect(x - 3, top - 3, 33, 5, fur)
        canvas.rect(x - 3, top + 1, 33, 1, 0xD5CCC4)
    }

    // MARK: Gifts

    private enum Gift: CaseIterable { case star, snowball, candyCane }

    private static let secondsPerGift = 7.0
    private static let openingTime = 3.0
    private static let closingTime = 6.4
    private static let giftX = 66.0
    /// When the snowball lands on his face.
    private static let impactTime = 3.9

    /// A gift shakes, then opens. The surprise is different each time.
    static func openGift(_ activity: Activity) {
        let gift = Gift.allCases[Int(activity.time / secondsPerGift) % Gift.allCases.count]
        let cycle = wrap(activity.time, secondsPerGift)
        let isOpen = cycle > openingTime && cycle < closingTime

        if gift == .snowball && isOpen {
            drawSnowballSurprise(activity, cycle: cycle)
            return
        }
        var pose = waitingPose(activity.time)
        if isOpen {
            pose.eyes = .happy
            pose.lift = abs(sin(activity.time * 7)) * 6
            pose.leftHand = (-4, -7)
            pose.rightHand = (2, -7)
        }
        _ = activity.drawBody(pose)
        if isOpen { drawSurprise(activity.canvas, gift, opening: opening(cycle)) }
        drawBox(activity.canvas, cycle: cycle, time: activity.time)
    }

    private static func waitingPose(_ time: Double) -> Pose {
        var pose = Pose.breathing(time)
        pose.gaze = 0.8
        pose.rightHand = (2, 2)
        return pose
    }

    /// 0 = closed, 1 = lid at its highest point.
    private static func opening(_ cycle: Double) -> Double {
        arc(progress(cycle, from: openingTime, to: closingTime))
    }

    // MARK: Snowball

    /// The ball flies out of the box and straight into his face. Then he shakes the snow off.
    private static func drawSnowballSurprise(_ activity: Activity, cycle: Double) {
        let canvas = activity.canvas
        let hasBeenHit = cycle > impactTime
        let isShakingItOff = cycle > 5.4

        var pose = Pose()
        pose.gaze = 0.8
        if isShakingItOff {
            pose.eyes = .happy
            pose.shift = frame(activity.time, rate: 14) % 2 == 0 ? 1 : -1
        } else if hasBeenHit {
            let recoil = 1 - progress(cycle, from: impactTime, to: impactTime + 0.5)
            pose.eyes = .closed
            pose.shift = -recoil * 4
            pose.squash = 1 + recoil * 4
            pose.leftHand = (-4, -3)
            pose.rightHand = (2, -3)
        } else {
            pose.eyes = .wide
            pose.leftHand = (-4, -6)
            pose.rightHand = (2, -6)
        }

        let body = activity.drawBody(pose)
        let face = (x: body.x + 15, y: body.top + 8)
        drawBox(canvas, cycle: cycle, time: activity.time)
        if !hasBeenHit {
            drawFlyingSnowball(canvas, to: face, amount: progress(cycle, from: openingTime, to: impactTime))
        } else {
            if !isShakingItOff { drawSnowOnFace(canvas, x: face.x, y: face.y) }
            canvas.burst(face.x, face.y, amount: progress(cycle, from: impactTime, to: impactTime + 0.7),
                         radius: 22, count: 18, colors: Palette.snow)
            canvas.burst(face.x, face.y, amount: progress(cycle, from: 5.4, to: 6.1),
                         radius: 18, count: 12, colors: Palette.snow)
        }
    }

    private static func drawFlyingSnowball(_ canvas: PixelCanvas, to face: (x: Double, y: Double), amount: Double) {
        let x = mix(giftX + 8, face.x, amount)
        let y = mix(PixelCanvas.ground - 14, face.y, amount) - arc(amount) * 34
        canvas.disc(x, y, 4, 0xB9D3EC)
        canvas.disc(x + 0.6, y - 0.6, 3, Palette.white)
    }

    private static func drawSnowOnFace(_ canvas: PixelCanvas, x: Double, y: Double) {
        canvas.rows(x, y - 4, [(-2, 5), (-4, 9), (-5, 11), (-5, 11), (-4, 9), (-3, 7), (-1, 3)], Palette.white)
        canvas.rect(x - 3, y + 3, 2, 3, 0xDCEEFC)
        canvas.rect(x + 3, y + 2, 2, 2, 0xDCEEFC)
    }

    // MARK: Box

    private static func drawSurprise(_ canvas: PixelCanvas, _ gift: Gift, opening: Double) {
        let y = PixelCanvas.ground - 16 - opening * 16
        switch gift {
        case .star:
            canvas.sprite(["...##...", "...##...", "########", ".######.", ".######.", ".##..##."], giftX + 4, y, 0xFFC02E)
        case .candyCane:
            canvas.sprite([".####.", "##..##", "##..##", "##....", "##....", "##....", "##...."], giftX + 5, y, Palette.white)
            canvas.sprite([".##...", "#.....", "....##", "##....", "......", "##....", "......"], giftX + 5, y, 0xE0343F)
        case .snowball:
            break
        }
    }

    private static func drawBox(_ canvas: PixelCanvas, cycle: Double, time: Double) {
        let isShaking = cycle > 2 && cycle < openingTime
        let shake: Double = isShaking ? (frame(time, rate: 14) % 2 == 0 ? 1 : -1) : 0
        let x = giftX + shake
        let ground = PixelCanvas.ground
        // Box
        canvas.rect(x, ground - 13, 16, 13, 0x3F7FD0)
        canvas.rect(x, ground - 13, 2, 13, 0x2C5CA0)
        canvas.rect(x + 7, ground - 13, 3, 13, Palette.gold)
        // Lid and bow
        let lidY = ground - 16 - opening(cycle) * 30
        canvas.rect(x - 1, lidY, 18, 4, 0x5C9BEA)
        canvas.rect(x + 7, lidY, 3, 4, Palette.gold)
        canvas.rect(x + 3, lidY - 3, 4, 3, Palette.gold)
        canvas.rect(x + 10, lidY - 3, 4, 3, Palette.gold)
    }
}

import Foundation
import QuartzCore

/// Draws Clawd's body: legs, torso, eyes and arms, plus what the outfit adds to it.
struct BodyRenderer {
    let canvas: PixelCanvas
    let outfit: Outfit
    let time: Double
    let reactions: BodyReactions

    private static let restingX = 30.0
    private static let bodyWidth = 28.0
    private static let bodyHeight = 20.0
    private static let legHeight = 5.0
    private static let handSize = 5.0

    @discardableResult
    func draw(_ requestedPose: Pose) -> BodyAnchor {
        let pose = addReactions(to: requestedPose)
        let height = (Self.bodyHeight - pose.squash).rounded()
        let legHeight = pose.showsLegs ? Self.legHeight : 0
        let x = (Self.restingX + pose.shift).rounded()
        let top = PixelCanvas.ground - pose.lift.rounded() - legHeight - height

        var anchor = BodyAnchor(x: x, top: top, leftHand: (x - 7, top + 10), rightHand: (x + 28, top + 10))

        outfit.drawBehind(canvas, anchor, time)
        if pose.showsLegs { drawLegs(pose, x: x, bodyBottom: top + height) }
        drawTorso(x: x, top: top, height: height)
        drawEyes(pose, x: x, top: top)
        outfit.drawWorn(canvas, anchor, time)

        let shoulderY = min(top + 9, top + height - 7)
        anchor.leftHand = drawArm(shoulder: (x - 4, shoulderY), hand: pose.leftHand)
        anchor.rightHand = drawArm(shoulder: (x + 27, shoulderY), hand: pose.rightHand)
        return anchor
    }

    /// A hop when clicked, and a soft squash after landing.
    private func addReactions(to pose: Pose) -> Pose {
        var pose = pose
        if let seconds = reactions.secondsSinceClick, seconds < 1 {
            pose.lift += arc(min(1, seconds / 0.5)) * 9
            if pose.eyes != .hidden { pose.eyes = .happy }
        }
        if let seconds = reactions.secondsSinceLanding, seconds < 0.35 {
            pose.squash += arc(seconds / 0.35) * 5
        }
        return pose
    }

    // MARK: Torso

    private func drawTorso(x: Double, top: Double, height: Double) {
        // The shaded left side gives the body its thickness.
        canvas.rect(x - 1, top, 1, height, Palette.bodyShade)
        canvas.rect(x - 2, top + 2, 1, height - 3, Palette.bodyShade)
        canvas.rect(x - 3, top + 4, 1, height - 6, Palette.bodyDeepShade)

        canvas.rect(x, top, Self.bodyWidth - 1, height, Palette.body)
        canvas.rect(x + Self.bodyWidth - 1, top + 1, 1, height - 1, Palette.body)
        canvas.rect(x, top + height - 1, Self.bodyWidth, 1, Palette.bodyShade)
    }

    // MARK: Legs

    private func drawLegs(_ pose: Pose, x: Double, bodyBottom: Double) {
        let raisesBackLeg = pose.backLegRaise > 0.05
        if raisesBackLeg { drawRaisedLeg(pose.backLegRaise, x: x, bodyBottom: bodyBottom) }

        for (index, offset) in [1.0, 8, 16, 23].enumerated() {
            let isBackLeg = index < 2
            if raisesBackLeg && isBackLeg { continue }
            drawLeg(index, pose, x: x + offset, bodyBottom: bodyBottom)
        }
    }

    private func drawLeg(_ index: Int, _ pose: Pose, x: Double, bodyBottom: Double) {
        let isEven = index % 2 == 0
        let isOuterLeg = index == 0 || index == 3
        var shift = isEven ? pose.legSwing : -pose.legSwing
        var raise = 0.0
        if let phase = pose.walkPhase {
            let legPhase = isEven ? phase : phase + .pi
            raise = (max(0, sin(legPhase)) * 2.4).rounded()
            shift = cos(legPhase) * 1.6
        }

        let legX = x + shift
        let length = Self.legHeight - raise
        canvas.rect(legX, bodyBottom, 4, length, isOuterLeg ? Palette.body : Palette.bodyShade)
        guard isOuterLeg else { return }
        canvas.rect(legX, bodyBottom, 1, length, Palette.bodyShade)
        if outfit.wearsSkates { drawSkate(x: legX, top: bodyBottom) }
    }

    private func drawSkate(x: Double, top: Double) {
        let boot: UInt32 = 0xF7F4EE
        let blade: UInt32 = 0x8FA6BC
        canvas.rect(x - 1, top + 1, 7, 2, boot)
        canvas.rect(x - 2, top + 4, 10, 1, blade)
        canvas.rect(x, top + 3, 1, 1, blade)
        canvas.rect(x + 4, top + 3, 1, 1, blade)
    }

    private func drawRaisedLeg(_ raise: Double, x: Double, bodyBottom: Double) {
        let footX = (x + 1 - 13 * raise).rounded()
        let footY = (bodyBottom - 1 - 5 * raise).rounded()
        canvas.line(from: (x + 1, bodyBottom - 3), to: (footX, footY), Palette.bodyShade, thickness: 5)
        canvas.line(from: (x + 2, bodyBottom - 4), to: (footX + 1, footY - 1), Palette.body, thickness: 4)
        guard outfit.wearsSkates else { return }

        // The skate is seen from the side, blade pointing backwards.
        let blade: UInt32 = 0x8FA6BC
        canvas.rect(footX - 3, footY - 2, 4, 8, 0xF7F4EE)
        canvas.rect(footX - 3, footY + 5, 4, 1, 0xC9D3DE)
        canvas.rect(footX - 5, footY - 3, 1, 11, blade)
        canvas.dot(footX - 4, footY, blade)
        canvas.dot(footX - 4, footY + 4, blade)
    }

    // MARK: Arms

    /// Draws a thick arm and returns the top left corner of the hand.
    private func drawArm(shoulder: (Double, Double), hand: (x: Double, y: Double)) -> (x: Double, y: Double) {
        let steps = max(1, Int(max(abs(hand.x), abs(hand.y)) / 2))
        let positions = (0...steps).map { step -> (x: Double, y: Double) in
            let amount = Double(step) / Double(steps)
            return ((shoulder.0 + hand.x * amount).rounded(), (shoulder.1 + hand.y * amount).rounded())
        }
        for position in positions {
            canvas.rect(position.x, position.y + Self.handSize, Self.handSize, 1, Palette.bodyShade)
        }
        for position in positions {
            canvas.rect(position.x, position.y, Self.handSize, Self.handSize, Palette.body)
        }
        return ((shoulder.0 + hand.x).rounded(), (shoulder.1 + hand.y).rounded())
    }

    // MARK: Eyes

    private func drawEyes(_ pose: Pose, x: Double, top: Double) {
        let gaze = (pose.gaze ?? reactions.mouseGaze) * 1.5
        let eyes = isBlinking(pose.eyes) ? .closed : pose.eyes
        let y = top + 6
        drawEye(eyes, x: (x + 6 + gaze).rounded(), y: y, isRightEye: false)
        drawEye(eyes, x: (x + 19 + gaze).rounded(), y: y, isRightEye: true)
    }

    private func isBlinking(_ eyes: Eyes) -> Bool {
        guard eyes == .open || eyes == .focused else { return false }
        return wrap(CACurrentMediaTime(), 4.1) < 0.13
    }

    private func drawEye(_ eyes: Eyes, x: Double, y: Double, isRightEye: Bool) {
        let ink = Palette.ink
        switch eyes {
        case .open:
            canvas.rect(x, y, 3, 5, ink)
        case .focused:
            canvas.rect(x, y, 3, 5, ink)
            drawEyebrow(x: x, y: y, isRaised: isRightEye)
        case .determined:
            canvas.sprite(["..###", "..###", "###..", "###..", "###.."], x - 1, y, ink)
        case .happy:
            canvas.sprite(["..##..", ".####.", "##..##"], x - 1, y + 1, ink)
        case .closed:
            canvas.rect(x - 1, y + 3, 5, 1, ink)
        case .wide:
            canvas.rect(x - 2, y - 2, 7, 8, Palette.white)
            canvas.rect(x, y, 3, 4, ink)
        case .dizzy:
            canvas.sprite(["#...#", ".#.#.", "..#..", ".#.#.", "#...#"], x - 1, y, ink)
        case .hidden:
            break
        }
    }

    private func drawEyebrow(x: Double, y: Double, isRaised: Bool) {
        if isRaised {
            canvas.rect(x - 1, y - 2, 2, 1, Palette.ink)
            canvas.rect(x + 1, y - 3, 3, 1, Palette.ink)
        } else {
            canvas.rect(x, y - 2, 4, 1, Palette.ink)
        }
    }
}

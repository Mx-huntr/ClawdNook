import Foundation

extension Outfit {
    static let clawd = Outfit(id: "clawd", name: "Clawd", drawActivity: ClawdDrawing.idle)
}

private enum ClawdDrawing {
    /// Breathes, waves, jumps twice, then looks around.
    static func idle(_ activity: Activity) {
        let time = activity.time
        let cycle = wrap(time, 12)
        var pose = Pose.breathing(time)

        switch cycle {
        case 3..<5:
            pose.eyes = .happy
            pose.rightHand = (3, -9 + sin(time * 14) * 2)
        case 7..<8.6:
            pose.eyes = .happy
            pose.squash = 0
            pose.lift = abs(sin((cycle - 7) * .pi / 0.8)) * 9
            pose.leftHand = (-4, -6)
            pose.rightHand = (2, -6)
        case 10...:
            pose.gaze = sin((cycle - 10) * .pi) > 0 ? 1.4 : -1.4
        default:
            break
        }
        _ = activity.drawBody(pose)
    }
}

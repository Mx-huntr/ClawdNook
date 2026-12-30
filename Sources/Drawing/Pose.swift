import Foundation

enum Eyes {
    case open, happy, closed, wide, determined, focused, dizzy, hidden
}

struct Pose {
    var shift: Double = 0
    var lift: Double = 0
    var squash: Double = 0

    var leftHand: (x: Double, y: Double) = (-3, 1)
    var rightHand: (x: Double, y: Double) = (1, 1)

    var eyes: Eyes = .open
    var gaze: Double?

    var showsLegs = true
    var walkPhase: Double?
    var legSwing: Double = 0
    var backLegRaise: Double = 0

    static func breathing(_ time: Double) -> Pose {
        var pose = Pose()
        pose.squash = sin(time * 2.4) > 0.3 ? 1 : 0
        return pose
    }
}

struct BodyAnchor {
    var x: Double
    var top: Double
    var leftHand: (x: Double, y: Double)
    var rightHand: (x: Double, y: Double)
}

struct BodyReactions {
    var mouseGaze: Double = 0
    var secondsSinceClick: Double?
    var secondsSinceLanding: Double?
}

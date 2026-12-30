import Foundation


/// What Clawd's eyes look like.
enum Eyes {
    case open, happy, closed, wide, determined, focused, dizzy, hidden
}

/// Everything that can move on Clawd's body. Distances are in canvas pixels.
struct Pose {
    /// Horizontal shift of the whole body.
    var shift: Double = 0
    /// Height above the ground.
    var lift: Double = 0
    /// How much the body is flattened.
    var squash: Double = 0

    /// Hand positions relative to the shoulders. A negative y raises the hand.
    var leftHand: (x: Double, y: Double) = (-3, 1)
    var rightHand: (x: Double, y: Double) = (1, 1)

    var eyes: Eyes = .open
    /// Where the eyes look, from -1 (left) to 1 (right). `nil` follows the mouse.
    var gaze: Double?

    var showsLegs = true
    /// Position in the walk cycle, or `nil` when standing still.
    var walkPhase: Double?
    /// Spreads the legs apart, for dangling in the air.
    var legSwing: Double = 0
    /// 0...1: how far the back leg is stretched out behind.
    var backLegRaise: Double = 0

    /// A calm idle pose with slow breathing.
    static func breathing(_ time: Double) -> Pose {
        var pose = Pose()
        pose.squash = sin(time * 2.4) > 0.3 ? 1 : 0
        return pose
    }
}

/// Where the body ended up on the canvas, so clothes and objects can be attached to it.
struct BodyAnchor {
    var x: Double
    var top: Double
    var leftHand: (x: Double, y: Double)
    var rightHand: (x: Double, y: Double)
}

/// Reactions added on top of any pose.
struct BodyReactions {
    var mouseGaze: Double = 0
    var secondsSinceClick: Double?
    var secondsSinceLanding: Double?
}

/// What Clawd is doing right now.
enum PetMode {
    /// Standing still, doing the activity of his outfit.
    case resting
    case walking
    /// Jumping on, into or off the Dock.
    case hopping
    /// Held by the mouse.
    case held
    /// Coming down with the parachute.
    case falling
    /// Dropping like a stone, after a click on the parachute.
    case plummeting
    /// Flat on the ground after that.
    case crashed
}

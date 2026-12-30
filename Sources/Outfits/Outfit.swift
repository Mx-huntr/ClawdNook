/// What an outfit needs to draw its activity.
struct Activity {
    let canvas: PixelCanvas
    /// Seconds since the activity started.
    let time: Double
    /// Draws Clawd in a pose and returns where his head and hands are.
    let drawBody: (Pose) -> BodyAnchor
}

/// How an outfit that slides or rolls behaves, instead of walking.
struct GlideStyle {
    /// Length of a stop when he only brakes and leaves again, in seconds.
    let brakeDuration: Double
    /// Length of a stop with a trick.
    let trickDuration: Double
}

/// A style: what Clawd wears everywhere, and what he does when he stops walking.
struct Outfit: Identifiable {
    typealias Clothing = (PixelCanvas, BodyAnchor, _ time: Double) -> Void

    let id: String
    let name: String
    /// Whether he takes walks between two activities.
    var canRoam = true
    /// Walking speed, in canvas pixels per second.
    var walkSpeed: Double = 14
    var wearsSkates = false
    /// Set for outfits that glide across the screen, like the skater.
    var glide: GlideStyle?
    /// True when the outfit covers the eyes, for example with sunglasses.
    var hidesEyes = false
    /// Drawn behind the body, like a backpack.
    var drawBehind: Clothing = { _, _, _ in }
    /// Drawn over the head and torso, like a hat.
    var drawWorn: Clothing = { _, _, _ in }
    let drawActivity: (Activity) -> Void
    /// Replaces the normal walk.
    var drawTravel: ((Activity) -> Void)?
    /// Replaces the normal jump over the edges of the Dock.
    var drawHop: ((Activity) -> Void)?
}

extension Outfit {
    /// Every style, in the order shown in the app. Add new outfits here.
    static let all: [Outfit] = [
        .clawd, .breakTime, .explorer, .sleep, .chef, .parachute, .gym,
        .skater, .skateboard, .builder, .christmas, .party, .wizard, .music, .rain, .astronaut,
    ]

    static func withID(_ id: String) -> Outfit {
        all.first { $0.id == id } ?? .clawd
    }

    /// The style that follows this one in the list.
    var next: Outfit {
        let index = Self.all.firstIndex { $0.id == id } ?? 0
        return Self.all[(index + 1) % Self.all.count]
    }
}

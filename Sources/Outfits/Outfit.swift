struct Activity {
    let canvas: PixelCanvas
    let time: Double
    let drawBody: (Pose) -> BodyAnchor
}

struct GlideStyle {
    let brakeDuration: Double
    let trickDuration: Double
}

struct Outfit: Identifiable {
    typealias Clothing = (PixelCanvas, BodyAnchor, _ time: Double) -> Void

    let id: String
    let name: String
    var canRoam = true
    var walkSpeed: Double = 14
    var wearsSkates = false
    var glide: GlideStyle?
    var hidesEyes = false
    var drawBehind: Clothing = { _, _, _ in }
    var drawWorn: Clothing = { _, _, _ in }
    let drawActivity: (Activity) -> Void
    var drawTravel: ((Activity) -> Void)?
    var drawHop: ((Activity) -> Void)?
}

extension Outfit {
    static let all: [Outfit] = [
        .clawd, .breakTime, .explorer, .sleep, .chef, .parachute, .gym,
        .skater, .skateboard, .builder, .christmas, .party, .wizard, .music, .rain, .astronaut,
    ]

    static func withID(_ id: String) -> Outfit {
        all.first { $0.id == id } ?? .clawd
    }

    var next: Outfit {
        let index = Self.all.firstIndex { $0.id == id } ?? 0
        return Self.all[(index + 1) % Self.all.count]
    }
}

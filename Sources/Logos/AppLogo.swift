import CoreGraphics

struct AppLogo: Identifiable {
    let id: String
    let name: String
    let visibleArea: CGRect
    let draw: (PixelCanvas) -> Void

    init(id: String, name: String, x: Double, y: Double, side: Double, draw: @escaping (PixelCanvas) -> Void) {
        self.id = id
        self.name = name
        visibleArea = CGRect(x: x, y: y, width: side, height: side)
        self.draw = draw
    }
}

extension AppLogo {
    static let standard = closeUp

    static let all: [AppLogo] = [
        .closeUp, .peekaboo, .hanging, .onTheDock,
        .nook, .tree, .house, .camping,
        .box, .coffee, .goodNight, .parachute,
        .moon, .skateboard, .console, .window,
        .letterN, .shadow,
    ]

    static func withID(_ id: String) -> AppLogo {
        all.first { $0.id == id } ?? .standard
    }
}

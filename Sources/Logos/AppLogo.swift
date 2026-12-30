import CoreGraphics

/// A logo the user can pick for the app.
struct AppLogo: Identifiable {
    let id: String
    let name: String
    /// The square part of the canvas shown in the logo. A smaller square means a closer view.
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
    /// The logo built into the app, used until another one is picked.
    static let standard = closeUp

    /// Every logo, in the order shown in the app. Add new logos here.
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

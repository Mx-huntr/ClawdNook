import Foundation

/// Shapes shared by several logos.
extension PixelCanvas {
    func fill(_ color: UInt32) {
        rect(0, 0, Double(Self.width), Double(Self.height), color)
    }

    /// Horizontal bands of color from top to bottom, for skies.
    func bands(from top: Double, _ bands: [(height: Double, color: UInt32)]) {
        var y = top
        for band in bands {
            rect(0, y, Double(Self.width), band.height, band.color)
            y += band.height
        }
    }

    /// A rectangle without its four corner pixels.
    func block(_ x: Double, _ y: Double, _ width: Double, _ height: Double, _ color: UInt32) {
        rect(x + 1, y, width - 2, height, color)
        rect(x, y + 1, width, height - 2, color)
    }

    /// A round-topped opening that goes down to `floor`.
    func arch(centerX: Double, centerY: Double, radius: Double, floor: Double, _ color: UInt32) {
        arch(centerX: centerX, centerY: centerY, radius: radius, floor: floor) { _, _ in color }
    }

    func arch(centerX: Double, centerY: Double, radius: Double, floor: Double,
              color: (_ x: Double, _ y: Double) -> UInt32) {
        for y in stride(from: centerY - radius, to: floor, by: 1) {
            for x in stride(from: centerX - radius, through: centerX + radius, by: 1) {
                let heightAboveCenter = max(0, centerY - y)
                let isInside = hypot(x - centerX, heightAboveCenter) <= radius + 0.3
                if isInside { dot(x, y, color(x, y)) }
            }
        }
    }

    func stars(_ positions: [(Double, Double)], opacity: Double = 1) {
        for position in positions { dot(position.0, position.1, Palette.white, opacity) }
    }

    func cloud(_ x: Double, _ y: Double) {
        rows(x, y, [(4, 6), (2, 11), (0, 16), (0, 16)], Palette.white)
        rect(x + 1, y + 4, 14, 1, 0xCFE6F5)
    }

    /// Clawd standing still. `feet` is the height of the floor under him.
    @discardableResult
    func clawd(feet: Double, outfit: Outfit = .clawd, eyes: Eyes = .happy, edit: (inout Pose) -> Void = { _ in }) -> BodyAnchor {
        var pose = Pose()
        pose.eyes = eyes
        pose.gaze = 0
        pose.lift = Self.ground - feet
        edit(&pose)
        return BodyRenderer(canvas: self, outfit: outfit, time: 0, reactions: BodyReactions()).draw(pose)
    }

    /// Two hands holding an edge, drawn in front of it.
    func grippingHands(_ xs: [Double], y: Double) {
        for x in xs {
            block(x, y, 6, 6, Palette.body)
            rect(x + 1, y + 5, 4, 1, Palette.bodyShade)
        }
    }
}

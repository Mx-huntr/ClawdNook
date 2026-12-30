import CoreGraphics
import Foundation

/// The transparent pixel grid Clawd is drawn on. (0, 0) is the top left corner.
///
/// All drawing methods take their arguments in the same order: position, size, color, opacity.
final class PixelCanvas {
    static let width = 88
    static let height = 84
    /// Clawd's feet rest on the bottom edge of the canvas.
    static let ground = Double(height)

    /// One premultiplied RGBA value per pixel.
    private var pixels = [UInt32](repeating: 0, count: width * height)

    func clear() {
        for index in pixels.indices { pixels[index] = 0 }
    }

    func isOpaque(_ x: Int, _ y: Int) -> Bool {
        guard contains(x, y) else { return false }
        let alpha = pixels[y * Self.width + x] >> 24
        return alpha > 40
    }

    private func contains(_ x: Int, _ y: Int) -> Bool {
        x >= 0 && y >= 0 && x < Self.width && y < Self.height
    }

    // MARK: Shapes

    /// Blends one pixel over what is already there.
    private func blend(_ x: Int, _ y: Int, _ color: UInt32, _ opacity: Double) {
        guard contains(x, y), opacity > 0 else { return }
        let index = y * Self.width + x
        let below = pixels[index]
        let alpha = min(1, opacity)

        func channel(_ source: UInt32, _ destination: UInt32) -> UInt32 {
            UInt32(Double(source & 255) * alpha + Double(destination & 255) * (1 - alpha))
        }
        let red = channel(color >> 16, below)
        let green = channel(color >> 8, below >> 8)
        let blue = channel(color, below >> 16)
        let newAlpha = UInt32((255 * alpha + Double(below >> 24) * (1 - alpha)).rounded())
        pixels[index] = red | green << 8 | blue << 16 | newAlpha << 24
    }

    private func gridPosition(_ value: Double) -> Int {
        Int((value + 0.5).rounded(.down))
    }

    func dot(_ x: Double, _ y: Double, _ color: UInt32, _ opacity: Double = 1) {
        blend(gridPosition(x), gridPosition(y), color, opacity)
    }

    func rect(_ x: Double, _ y: Double, _ width: Double, _ height: Double, _ color: UInt32, _ opacity: Double = 1) {
        let left = gridPosition(x)
        let top = gridPosition(y)
        let columns = Int(width.rounded())
        let lines = Int(height.rounded())
        guard columns > 0, lines > 0 else { return }

        for pixelY in top..<(top + lines) {
            for pixelX in left..<(left + columns) {
                blend(pixelX, pixelY, color, opacity)
            }
        }
    }

    func disc(_ centerX: Double, _ centerY: Double, _ radius: Double, _ color: UInt32) {
        let reach = Int(radius.rounded(.up))
        let limit = radius * radius + radius * 0.6
        let middleX = Int(centerX.rounded())
        let middleY = Int(centerY.rounded())

        for dy in -reach...reach {
            for dx in -reach...reach where Double(dx * dx + dy * dy) <= limit {
                blend(middleX + dx, middleY + dy, color, 1)
            }
        }
    }

    func line(from start: (Double, Double), to end: (Double, Double), _ color: UInt32, thickness: Double = 1) {
        let distance = max(abs(end.0 - start.0), abs(end.1 - start.1))
        let steps = max(1, Int(distance.rounded(.up)))
        for step in 0...steps {
            let amount = Double(step) / Double(steps)
            rect(mix(start.0, end.0, amount), mix(start.1, end.1, amount), thickness, thickness, color)
        }
    }

    /// Draws a stepped shape, one pixel line at a time. Each row is (offset from `x`, width).
    func rows(_ x: Double, _ y: Double, _ rows: [(Double, Double)], _ color: UInt32) {
        for (line, row) in rows.enumerated() {
            rect(x + row.0, y + Double(line), row.1, 1, color)
        }
    }

    /// Draws a small picture made of text: every "#" becomes a pixel.
    func sprite(_ picture: [String], _ x: Double, _ y: Double, _ color: UInt32, _ opacity: Double = 1) {
        for (line, row) in picture.enumerated() {
            for (column, character) in row.enumerated() where character == "#" {
                dot(x + Double(column), y + Double(line), color, opacity)
            }
        }
    }

    /// Particles flying out of a point. `amount` goes from 0 (start) to 1 (gone).
    func burst(_ x: Double, _ y: Double, amount: Double, radius: Double, count: Int, colors: [UInt32]) {
        guard amount > 0, amount < 1 else { return }
        for index in 0..<count {
            let angle = Double(index) / Double(count) * 2 * .pi + pseudoRandom(index, 9) * 0.4
            let distance = radius * (0.55 + 0.45 * pseudoRandom(index, 10)) * sqrt(amount)
            let fallen = 6 * amount * amount
            rect(x + cos(angle) * distance, y + sin(angle) * distance + fallen, 2, 2,
                 colors[index % colors.count], 1 - amount * amount)
        }
    }

    // MARK: Export

    /// The finished picture, mirrored when Clawd faces left.
    func makeImage(mirrored: Bool = false) -> CGImage {
        let output = mirrored ? mirroredPixels() : pixels
        let data = output.withUnsafeBytes { Data($0) }
        return CGImage(
            width: Self.width, height: Self.height,
            bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: Self.width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: CGDataProvider(data: data as CFData)!,
            decode: nil, shouldInterpolate: false, intent: .defaultIntent
        )!
    }

    private func mirroredPixels() -> [UInt32] {
        var result = pixels
        for y in 0..<Self.height {
            for x in 0..<Self.width {
                result[y * Self.width + x] = pixels[y * Self.width + (Self.width - 1 - x)]
            }
        }
        return result
    }
}

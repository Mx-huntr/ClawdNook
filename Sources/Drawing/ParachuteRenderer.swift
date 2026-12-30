import Foundation

/// Draws the open parachute above Clawd.
struct ParachuteRenderer {
    let canvas: PixelCanvas

    /// The canopy stays above this canvas line, and Clawd below it.
    static let lowestLine = 31

    /// `sway` shifts the canopy sideways, in canvas pixels.
    func draw(above body: BodyAnchor, sway: Double) {
        let centerX = Double(PixelCanvas.width) / 2 + sway
        drawRopes(body, centerX: centerX)
        drawCanopy(centerX: centerX)
    }

    /// The popped canopy shrinks into a rag that flaps in the wind. `time` starts at the click.
    func drawDeflating(above body: BodyAnchor, time: Double) {
        let amount = smooth(progress(time, from: 0, to: 0.6))
        let centerX = Double(PixelCanvas.width) / 2 + sin(time * 9) * 3 * amount
        let halfWidth = mix(38, 13, amount).rounded()
        let height = mix(18, 13, amount)
        let bottom = mix(26, 36, amount)

        // Loose ropes
        for side in [-1.0, 1] {
            let hand = side < 0 ? body.leftHand : body.rightHand
            canvas.line(from: (centerX + side * (halfWidth - 3), bottom - 1), to: (hand.x + 2, hand.y), 0x2A2A2E, thickness: 2)
        }
        for offset in stride(from: -halfWidth, through: halfWidth, by: 1) {
            let position = offset / (halfWidth + 0.5)
            let flutter = sin(offset * 0.7 + time * 24) * 2.5 * amount
            let columnTop = (bottom - height * sqrt(1 - position * position) + flutter).rounded()
            let columnBottom = (bottom + 2 + flutter).rounded()
            let color = abs(position) < 0.5 ? Palette.cream : (position < -0.65 ? Palette.parachuteShade : Palette.parachuteBlue)
            canvas.rect(centerX + offset, columnTop, 1, columnBottom - columnTop, color)
            canvas.rect(centerX + offset, columnTop, 1, 2, Palette.parachuteBlue)
            canvas.rect(centerX + offset, columnBottom - 2, 1, 2, Palette.parachuteEdge)
        }
    }

    private func drawRopes(_ body: BodyAnchor, centerX: Double) {
        let color: UInt32 = 0x2A2A2E
        canvas.line(from: (centerX - 34, 29), to: (body.leftHand.x + 1, body.leftHand.y), color, thickness: 2)
        canvas.line(from: (centerX + 34, 29), to: (body.rightHand.x + 2, body.rightHand.y), color, thickness: 2)
        canvas.line(from: (centerX - 16, 26), to: (body.x + 1, body.top - 1), color, thickness: 2)
        canvas.line(from: (centerX + 16, 26), to: (body.x + 25, body.top - 1), color, thickness: 2)
    }

    /// The canopy is built column by column, two pixels at a time to keep chunky steps.
    private func drawCanopy(centerX: Double) {
        for offset in -38...38 {
            let column = Double(offset / 2 * 2)
            let position = column / 38.5
            let top = (6 + 18 * (1 - sqrt(1 - position * position))).rounded()
            let bottom = (24 + 6 * position * position).rounded()
            for y in stride(from: top, to: bottom, by: 1) {
                let color = canopyColor(offset: offset, column: column, y: y, top: top, bottom: bottom)
                canvas.dot(centerX + Double(offset), y, color)
            }
        }
    }

    private func canopyColor(offset: Int, column: Double, y: Double, top: Double, bottom: Double) -> UInt32 {
        if y >= bottom - 2 { return Palette.parachuteEdge }
        let panelBottom = bottom - (abs(column) < 11 ? 6 : 3)
        let isInPanel = abs(column) <= 21 && y >= top + 4 && y < panelBottom
        if isInPanel { return Palette.cream }
        return offset < -24 ? Palette.parachuteShade : Palette.parachuteBlue
    }
}

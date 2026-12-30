import AppKit

/// Ready-made pictures of Clawd for the interface.
enum PetImages {
    /// Clawd in an outfit, without the empty space above him.
    static func preview(of outfit: Outfit, time: Double) -> CGImage {
        let canvas = PixelCanvas()
        let mode: PetMode = outfit.glide != nil ? .walking : .resting
        PetRenderer(canvas: canvas, outfit: outfit, time: time).draw(mode)
        return crop(canvas, CGRect(x: 0, y: 18, width: 88, height: 66))
    }

    static func menuBarIcon() -> NSImage {
        let canvas = PixelCanvas()
        PetRenderer(canvas: canvas, outfit: .clawd, time: 1.8).draw(.resting)
        let picture = crop(canvas, CGRect(x: 22, y: 56, width: 42, height: 28))
        return NSImage(size: NSSize(width: 21, height: 14), flipped: false) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.interpolationQuality = .none
            context.draw(picture, in: rect)
            return true
        }
    }

    private static func crop(_ canvas: PixelCanvas, _ area: CGRect) -> CGImage {
        let image = canvas.makeImage()
        return image.cropping(to: area) ?? image
    }
}

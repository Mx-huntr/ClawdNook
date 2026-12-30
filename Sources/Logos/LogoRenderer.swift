import CoreGraphics

/// Turns a logo into a picture shaped like a macOS app icon.
enum LogoRenderer {
    private static let fullSize = 1024

    /// Margin and corner radius of macOS icons, as parts of the full size.
    private static let margin = 107.0 / 1024
    private static let cornerRadius = 182.0 / 1024

    private static let thumbnailSize = 256
    private static var savedThumbnails: [String: CGImage] = [:]

    /// A small picture for the panel. It is kept, so the panel does not draw it again.
    static func thumbnail(of logo: AppLogo) -> CGImage {
        if let thumbnail = savedThumbnails[logo.id] { return thumbnail }
        let thumbnail = picture(of: logo, size: thumbnailSize)
        savedThumbnails[logo.id] = thumbnail
        return thumbnail
    }

    static func picture(of logo: AppLogo, size: Int = fullSize) -> CGImage {
        let canvas = PixelCanvas()
        logo.draw(canvas)
        let pixels = canvas.makeImage().cropping(to: logo.visibleArea)!

        let context = CGContext(
            data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        let side = Double(size)
        let tile = CGRect(x: 0, y: 0, width: side, height: side).insetBy(dx: margin * side, dy: margin * side)
        let radius = cornerRadius * side
        context.addPath(CGPath(roundedRect: tile, cornerWidth: radius, cornerHeight: radius, transform: nil))
        context.clip()
        context.interpolationQuality = .none
        context.draw(pixels, in: tile)
        return context.makeImage()!
    }
}

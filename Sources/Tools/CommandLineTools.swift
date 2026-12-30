import AppKit
import SwiftUI

/// Renders pictures without starting the app:
/// - `--icon <file> [logo]`: the app icon, used by build.sh
/// - `--strip <file> <outfit> [travel|pop|crash] [start=<seconds>]`: eight images of an outfit's activity,
///   of how he moves around, or of his fall when the parachute is popped
/// - `--panel <file> <light|dark> <styles|behavior|logo|general> [changed]`: the control panel,
///   with "changed" to show the reset buttons
enum CommandLineTools {
    /// Returns false when the arguments do not ask for a picture.
    static func run(_ arguments: [String]) -> Bool {
        guard arguments.count >= 3 else { return false }
        let options = Array(arguments.dropFirst(3))
        switch arguments[1] {
        case "--icon": renderIcon(to: arguments[2], logoID: options.first ?? "")
        case "--strip": renderStrip(to: arguments[2], outfitID: options.first ?? "", mode: stripMode(in: options), start: startTime(in: options))
        case "--panel": renderPanel(to: arguments[2], options: options)
        default: return false
        }
        return true
    }

    private static func renderIcon(to path: String, logoID: String) {
        let picture = LogoRenderer.picture(of: AppLogo.withID(logoID))
        save(NSBitmapImageRep(cgImage: picture), to: path)
    }

    private static func renderStrip(to path: String, outfitID: String, mode: PetMode, start: Double) {
        let outfit = Outfit.withID(outfitID)
        let zoom = 4
        let width = PixelCanvas.width * zoom
        let height = PixelCanvas.height * zoom
        let secondsPerImage = 0.45

        savePicture(width: width * 4, height: height * 2, to: path) { context in
            context.setFillColor(CGColor(gray: 0.35, alpha: 1))
            context.fill(CGRect(x: 0, y: 0, width: width * 4, height: height * 2))
            let canvas = PixelCanvas()
            for index in 0..<8 {
                let time = start + Double(index) * secondsPerImage
                PetRenderer(canvas: canvas, outfit: outfit, time: time).draw(mode)
                let origin = CGPoint(x: index % 4 * width, y: (1 - index / 4) * height)
                context.draw(canvas.makeImage(), in: CGRect(origin: origin, size: CGSize(width: width, height: height)))
            }
        }
    }

    private static func stripMode(in options: [String]) -> PetMode {
        if options.contains("travel") { return .walking }
        if options.contains("pop") { return .plummeting }
        if options.contains("crash") { return .crashed }
        return .resting
    }

    private static func startTime(in options: [String]) -> Double {
        let option = options.first { $0.hasPrefix("start=") }
        return option.flatMap { Double($0.dropFirst("start=".count)) } ?? 0
    }

    private static func renderPanel(to path: String, options: [String]) {
        _ = NSApplication.shared
        // Separate storage, so rendering never touches the user's own settings.
        let storeName = "clawdnook-panel-preview-\(ProcessInfo.processInfo.processIdentifier)"
        let store = UserDefaults(suiteName: storeName)!
        defer { store.removePersistentDomain(forName: storeName) }
        let settings = PetSettings(store: store)
        settings.appearance = Appearance(rawValue: options.first ?? "") ?? .light

        if options.contains("changed") {
            settings.walkSpeed = 2
            settings.size = 3
        }

        let tab = PanelTab(rawValue: options.dropFirst().first ?? "") ?? .styles
        let view = NSHostingView(rootView: ControlPanelView(settings: settings, loginItem: LoginItem(), onJump: {}, tab: tab))
        view.frame = NSRect(origin: .zero, size: ControlPanelView.size)
        let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.appearance = NSAppearance(named: settings.appearance == .dark ? .darkAqua : .aqua)
        window.contentView = view
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))

        let picture = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: picture)
        save(picture, to: path)
    }

    // MARK: Files

    private static func savePicture(width: Int, height: Int, to path: String, draw: (CGContext) -> Void) {
        let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        context.interpolationQuality = .none
        draw(context)
        save(NSBitmapImageRep(cgImage: context.makeImage()!), to: path)
    }

    private static func save(_ picture: NSBitmapImageRep, to path: String) {
        do {
            try picture.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
        } catch {
            print("Could not write \(path): \(error.localizedDescription)")
            exit(1)
        }
    }
}

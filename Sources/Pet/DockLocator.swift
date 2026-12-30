import AppKit

enum DockLocator {
    private typealias GetRectFunction = @convention(c) (UnsafeMutablePointer<CGRect>) -> Void

    // macOS has no public way to ask for the Dock's exact edges, so this looks up a system function by name.
    // If a future macOS removes it, the Dock is simply ignored.
    private static let getRect: GetRectFunction? = {
        let allLoadedLibraries = UnsafeMutableRawPointer(bitPattern: -2)
        guard let symbol = dlsym(allLoadedLibraries, "CoreDockGetRect") else { return nil }
        return unsafeBitCast(symbol, to: GetRectFunction.self)
    }()

    static func currentFrame() -> NSRect? {
        guard let getRect, let mainScreen = NSScreen.screens.first else { return nil }
        var rect = CGRect.zero
        getRect(&rect)

        // The system function counts from the top of the screen, AppKit from the bottom.
        let frame = NSRect(x: rect.minX, y: mainScreen.frame.maxY - rect.maxY, width: rect.width, height: rect.height)
        // TODO: handle a Dock on the left or right side, it is ignored for now
        let isAtTheBottom = frame.width > frame.height && frame.height > 20
        let center = NSPoint(x: frame.midX, y: frame.midY)
        guard isAtTheBottom, let screen = NSScreen.screens.first(where: { $0.frame.contains(center) }) else { return nil }

        let isShown = screen.visibleFrame.minY > screen.frame.minY + 20
        return isShown ? frame : nil
    }
}

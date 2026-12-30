import AppKit

/// The transparent window that contains only Clawd.
final class PetWindow: NSPanel {
    let petView = PetView()

    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        hidesOnDeactivate = false
        // Hiding the app hides its panel, not Clawd. He has his own switch.
        canHide = false
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        contentView = petView
    }

    /// By default macOS pushes windows below the menu bar. Clawd must be able to go up there.
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect {
        frameRect
    }

    /// In front of the Dock, or behind every other window when `staysOnTop` is false.
    func setStaysOnTop(_ staysOnTop: Bool) {
        let reference: CGWindowLevelKey = staysOnTop ? .dockWindow : .desktopIconWindow
        level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(reference)) + 1)
    }
}

/// Shows the current image and forwards mouse events.
final class PetView: NSView {
    var onMouseDown: () -> Void = {}
    var onMouseDragged: () -> Void = {}
    var onMouseUp: (_ clickCount: Int) -> Void = { _ in }
    var makeMenu: () -> NSMenu? = { nil }

    init() {
        super.init(frame: .zero)
        wantsLayer = true
        layer?.magnificationFilter = .nearest
        layer?.contentsGravity = .resize
    }

    required init?(coder: NSCoder) {
        fatalError("PetView is only created in code")
    }

    func show(_ image: CGImage) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer?.contents = image
        CATransaction.commit()
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseDown(with event: NSEvent) { onMouseDown() }
    override func mouseDragged(with event: NSEvent) { onMouseDragged() }
    override func mouseUp(with event: NSEvent) { onMouseUp(event.clickCount) }
    override func menu(for event: NSEvent) -> NSMenu? { makeMenu() }
}

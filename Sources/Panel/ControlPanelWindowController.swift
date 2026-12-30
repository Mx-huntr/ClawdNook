import AppKit
import Combine
import SwiftUI

/// Shows and hides the control panel window.
final class ControlPanelWindowController: NSObject, NSWindowDelegate {
    private let window: NSWindow
    private let makeContent: () -> NSView
    private var subscription: AnyCancellable?

    init(settings: PetSettings, loginItem: LoginItem, onJump: @escaping () -> Void) {
        makeContent = {
            FullHeightHostingView(rootView: ControlPanelView(settings: settings, loginItem: loginItem, onJump: onJump))
        }
        window = NSWindow(
            contentRect: NSRect(origin: .zero, size: ControlPanelView.size),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered, defer: false
        )
        super.init()

        window.title = AppInfo.name
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        // Opens on the desktop the user is looking at, not on the one where it was last seen.
        window.collectionBehavior = .moveToActiveSpace
        window.setContentSize(ControlPanelView.size)
        window.center()
        window.delegate = self

        subscription = settings.$appearance.sink { [window] appearance in
            window.appearance = NSAppearance(named: appearance == .dark ? .darkAqua : .aqua)
        }
    }

    /// The app gets a Dock icon only while its panel is open.
    func show() {
        if !window.isVisible && !window.isMiniaturized { window.contentView = makeContent() }
        NSApp.setActivationPolicy(.regular)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    /// Removing the content stops its animations, so a closed panel costs nothing.
    func windowWillClose(_ notification: Notification) {
        window.contentView = NSView()
        NSApp.setActivationPolicy(.accessory)
    }
}

/// Lets the panel draw under the transparent title bar instead of adding empty space for it.
private final class FullHeightHostingView<Content: View>: NSHostingView<Content> {
    override var safeAreaInsets: NSEdgeInsets { NSEdgeInsetsZero }
}

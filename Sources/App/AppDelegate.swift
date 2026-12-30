import AppKit

/// Creates the parts of the app and connects them.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let settings = PetSettings()
    private let loginItem = LoginItem()
    private lazy var icon = AppIcon(settings: settings)
    private lazy var pet = PetController(settings: settings)
    private lazy var panel = ControlPanelWindowController(
        settings: settings, loginItem: loginItem,
        onJump: { [weak self] in self?.jump() }
    )
    private lazy var menuBuilder = PetMenuBuilder(
        settings: settings, loginItem: loginItem,
        onOpenPanel: { [weak self] in self?.panel.show() },
        onJump: { [weak self] in self?.jump() }
    )
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = MainMenu.make()
        pet.window.petView.makeMenu = { [weak self] in self?.menuBuilder.makeMenu() }
        pet.start()
        icon.start()
        addStatusItem()
        if !wasOpenedAtLogin { panel.show() }
    }

    /// Called when the app is opened again while it is already running.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        panel.show()
        return false
    }

    private func jump() {
        settings.isPetVisible = true
        pet.jumpWithParachute()
    }

    private func addStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = PetImages.menuBarIcon()
        item.button?.toolTip = AppInfo.name
        let menu = NSMenu()
        menu.delegate = menuBuilder
        item.menu = menu
        statusItem = item
    }

    /// At login Clawd appears alone, without the control panel.
    private var wasOpenedAtLogin: Bool {
        guard let event = NSAppleEventManager.shared().currentAppleEvent,
              event.eventID == AEEventID(kAEOpenApplication) else { return false }
        return event.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue == OSType(keyAELaunchedAsLogInItem)
    }
}

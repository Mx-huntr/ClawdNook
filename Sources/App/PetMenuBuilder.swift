import AppKit

/// Builds the menu shown by a right click on Clawd and by the menu bar icon.
final class PetMenuBuilder: NSObject, NSMenuDelegate {
    private let settings: PetSettings
    private let loginItem: LoginItem
    private let onOpenPanel: () -> Void
    private let onJump: () -> Void

    init(settings: PetSettings, loginItem: LoginItem, onOpenPanel: @escaping () -> Void, onJump: @escaping () -> Void) {
        self.settings = settings
        self.loginItem = loginItem
        self.onOpenPanel = onOpenPanel
        self.onJump = onJump
    }

    func makeMenu() -> NSMenu {
        let menu = NSMenu()
        menu.items = makeItems()
        return menu
    }

    /// Refreshes the menu bar menu each time it opens, so the check marks are right.
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        makeItems().forEach(menu.addItem)
    }

    private func makeItems() -> [NSMenuItem] {
        loginItem.refresh()
        return [
            ActionMenuItem("Open \(AppInfo.name)…", action: onOpenPanel),
            ActionMenuItem("Jump with parachute", action: onJump),
            .separator(),
            submenu("Style", items: styleItems()),
            submenu("Home", items: homeItems()),
            toggle("Walk around", \.walksAround),
            toggle("Change style automatically", \.changesOutfit),
            ActionMenuItem("Open at login", isChecked: loginItem.isEnabled) { [loginItem] in
                loginItem.setEnabled(!loginItem.isEnabled)
            },
            .separator(),
            ActionMenuItem(settings.isPetVisible ? "Hide Clawd" : "Show Clawd") { [settings] in
                settings.isPetVisible.toggle()
            },
            ActionMenuItem("Quit") { NSApp.terminate(nil) },
        ]
    }

    private func styleItems() -> [NSMenuItem] {
        Outfit.all.map { outfit in
            ActionMenuItem(outfit.name, isChecked: outfit.id == settings.outfitID) { [settings] in
                settings.chooseOutfit(outfit)
            }
        }
    }

    private func homeItems() -> [NSMenuItem] {
        Home.allCases.map { home in
            ActionMenuItem(home.title, isChecked: home == settings.home) { [settings] in settings.home = home }
        }
    }

    private func toggle(_ title: String, _ setting: ReferenceWritableKeyPath<PetSettings, Bool>) -> NSMenuItem {
        ActionMenuItem(title, isChecked: settings[keyPath: setting]) { [settings] in
            settings[keyPath: setting].toggle()
        }
    }

    private func submenu(_ title: String, items: [NSMenuItem]) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        let submenu = NSMenu()
        submenu.items = items
        item.submenu = submenu
        return item
    }
}

/// A menu item that runs a closure.
private final class ActionMenuItem: NSMenuItem {
    private let onSelect: () -> Void

    init(_ title: String, isChecked: Bool = false, action: @escaping () -> Void) {
        onSelect = action
        super.init(title: title, action: #selector(select), keyEquivalent: "")
        target = self
        state = isChecked ? .on : .off
    }

    required init(coder: NSCoder) {
        fatalError("ActionMenuItem is only created in code")
    }

    @objc private func select() { onSelect() }
}

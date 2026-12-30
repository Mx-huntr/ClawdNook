import AppKit
import Combine

/// Shows the chosen logo in the Dock and in the Finder.
final class AppIcon {
    private let settings: PetSettings
    private var subscription: AnyCancellable?

    init(settings: PetSettings) {
        self.settings = settings
    }

    func start() {
        showInDock(settings.logo)
        // A new version of the app comes with the standard logo: put the chosen one back.
        if hasCustomFinderIcon != (settings.logo.id != AppLogo.standard.id) { showInFinder(settings.logo) }

        subscription = settings.$logoID.dropFirst().removeDuplicates().sink { [weak self] id in
            let logo = AppLogo.withID(id)
            self?.showInDock(logo)
            self?.showInFinder(logo)
        }
    }

    private func showInDock(_ logo: AppLogo) {
        NSApp.applicationIconImage = image(of: logo)
    }

    /// The Finder keeps this icon even when the app is closed. `nil` brings back the built-in one.
    private func showInFinder(_ logo: AppLogo) {
        let isStandard = logo.id == AppLogo.standard.id
        NSWorkspace.shared.setIcon(isStandard ? nil : image(of: logo), forFile: Bundle.main.bundlePath)
    }

    private func image(of logo: AppLogo) -> NSImage {
        NSImage(cgImage: LogoRenderer.picture(of: logo), size: NSSize(width: 512, height: 512))
    }

    /// macOS stores a custom icon in a hidden file named "Icon" plus a carriage return.
    private var hasCustomFinderIcon: Bool {
        FileManager.default.fileExists(atPath: Bundle.main.bundlePath + "/Icon\r")
    }
}

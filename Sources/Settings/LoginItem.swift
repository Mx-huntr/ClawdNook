import ServiceManagement

/// Opens the app when the user logs in to the Mac.
final class LoginItem: ObservableObject {
    @Published private(set) var isEnabled = SMAppService.mainApp.status == .enabled
    @Published private(set) var errorMessage: String?

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
        refresh()
        if enabled && SMAppService.mainApp.status == .requiresApproval {
            errorMessage = "Allow \(AppInfo.name) in System Settings > General > Login Items."
        }
    }

    /// The user can also change this in System Settings.
    func refresh() {
        isEnabled = SMAppService.mainApp.status == .enabled
        if isEnabled { errorMessage = nil }
    }
}

import SwiftUI

/// Size, animation and app options.
struct GeneralTab: View {
    @ObservedObject var settings: PetSettings
    @ObservedObject var loginItem: LoginItem
    @Environment(\.panelTheme) private var theme

    var body: some View {
        VStack(spacing: 14) {
            displayCard
            appCard
            Button("Reset all settings to default") { settings.resetAll() }
                .disabled(settings.isEverythingDefault)
            note("Your style, logo and theme stay the same.")
        }
        .onAppear { loginItem.refresh() }
    }

    private var displayCard: some View {
        SettingsCard(title: "Clawd", onReset: settings.resetAction(for: .display)) {
            SettingSlider(title: "Size", value: $settings.size, range: 1...5, step: 0.5, format: ValueFormat.multiplier)
            SettingSlider(title: "Animation speed", value: $settings.animationSpeed, range: 0.3...2.5, step: 0.1, format: ValueFormat.multiplier)
            SettingToggle(title: "Show Clawd", isOn: $settings.isPetVisible)
            SettingToggle(title: "Eyes follow the mouse", isOn: $settings.eyesFollowMouse)
            SettingToggle(title: "Stay in front of windows", isOn: staysOnTop)
                .disabled(settings.home.hasGravity)
            if settings.home.hasGravity {
                note("He always stays in front while he lives on the Dock.")
            }
        }
    }

    private var appCard: some View {
        SettingsCard(title: "App") {
            HStack {
                Text("Theme")
                Spacer()
                Picker("Theme", selection: $settings.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 130)
            }
            SettingToggle(title: "Open at login", isOn: opensAtLogin)
            if let message = loginItem.errorMessage { note(message) }
        }
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11))
            .foregroundColor(theme.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var staysOnTop: Binding<Bool> {
        Binding(get: { settings.home.hasGravity || settings.staysOnTop }, set: { settings.staysOnTop = $0 })
    }

    private var opensAtLogin: Binding<Bool> {
        Binding(get: { loginItem.isEnabled }, set: { loginItem.setEnabled($0) })
    }
}

import SwiftUI

enum PanelTab: String, CaseIterable, Identifiable {
    case styles, behavior, logo, general

    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}

/// The whole control panel: current style on top, then the tabs.
struct ControlPanelView: View {
    static let size = CGSize(width: 380, height: 590)

    @ObservedObject var settings: PetSettings
    let loginItem: LoginItem
    let onJump: () -> Void
    @State var tab = PanelTab.styles

    private var theme: PanelTheme { .matching(settings.appearance) }

    var body: some View {
        VStack(spacing: 12) {
            header
            tabPicker
            ScrollView(showsIndicators: false) {
                tabContent.padding(.horizontal, 1).padding(.vertical, 1)
            }
            footer
        }
        .padding(.horizontal, 16)
        .padding(.top, 22)
        .padding(.bottom, 12)
        .frame(width: Self.size.width, height: Self.size.height)
        .font(.system(size: 13))
        .foregroundColor(theme.text)
        .tint(theme.accent)
        .background(theme.background)
        .environment(\.panelTheme, theme)
        .environment(\.colorScheme, settings.appearance == .dark ? .dark : .light)
    }

    private var header: some View {
        HStack(spacing: 14) {
            PetPreview(outfit: settings.outfit, isAnimated: true)
                .frame(width: 132, height: 99)
            VStack(alignment: .leading, spacing: 8) {
                Text(settings.outfit.name)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                Button("Jump with parachute", action: onJump)
                    .buttonStyle(.borderedProminent)
            }
            Spacer(minLength: 0)
        }
    }

    private var tabPicker: some View {
        Picker("Section", selection: $tab) {
            ForEach(PanelTab.allCases) { Text($0.title).tag($0) }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
    }

    @ViewBuilder private var tabContent: some View {
        switch tab {
        case .styles: StylesTab(settings: settings)
        case .behavior: BehaviorTab(settings: settings)
        case .logo: LogoTab(settings: settings)
        case .general: GeneralTab(settings: settings, loginItem: loginItem)
        }
    }

    private var footer: some View {
        HStack(spacing: 4) {
            Text("Made by")
            Link(AppInfo.author, destination: AppInfo.authorURL)
                .foregroundColor(theme.accent)
        }
        .font(.system(size: 11))
        .foregroundColor(theme.secondaryText)
    }
}

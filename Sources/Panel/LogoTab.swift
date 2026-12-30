import SwiftUI

/// The grid of all logos. A click changes the icon of the app.
struct LogoTab: View {
    @ObservedObject var settings: PetSettings
    @Environment(\.panelTheme) private var theme
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        VStack(spacing: 10) {
            Text("Pick the icon of the app in the Dock and the Finder.")
                .font(.system(size: 11))
                .foregroundColor(theme.secondaryText)
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(AppLogo.all) { logo in
                    LogoButton(logo: logo, isSelected: logo.id == settings.logo.id) {
                        settings.logoID = logo.id
                    }
                }
            }
        }
    }
}

private struct LogoButton: View {
    let logo: AppLogo
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        PictureButton(title: logo.name, isSelected: isSelected, onSelect: onSelect) { _ in
            Image(decorative: LogoRenderer.thumbnail(of: logo), scale: 1)
                .resizable()
                .aspectRatio(contentMode: .fit)
        }
    }
}

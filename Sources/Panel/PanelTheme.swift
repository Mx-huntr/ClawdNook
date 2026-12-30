import SwiftUI

/// Colors of the control panel, in light and dark.
struct PanelTheme {
    let background: Color
    let card: Color
    let selectedCard: Color
    let border: Color
    let text: Color
    let secondaryText: Color
    let accent = Color(red: 0.91, green: 0.42, blue: 0.27)

    static let light = PanelTheme(
        background: Color(red: 0.98, green: 0.965, blue: 0.94),
        card: .white,
        selectedCard: Color(red: 1, green: 0.925, blue: 0.885),
        border: Color.black.opacity(0.08),
        text: Color(red: 0.16, green: 0.13, blue: 0.11),
        secondaryText: Color(red: 0.43, green: 0.39, blue: 0.36)
    )
    static let dark = PanelTheme(
        background: Color(red: 0.115, green: 0.105, blue: 0.1),
        card: Color(red: 0.17, green: 0.158, blue: 0.15),
        selectedCard: Color(red: 0.29, green: 0.185, blue: 0.15),
        border: Color.white.opacity(0.09),
        text: Color(red: 0.96, green: 0.94, blue: 0.92),
        secondaryText: Color(red: 0.69, green: 0.65, blue: 0.62)
    )

    static func matching(_ appearance: Appearance) -> PanelTheme {
        appearance == .dark ? .dark : .light
    }
}

private struct PanelThemeKey: EnvironmentKey {
    static let defaultValue = PanelTheme.light
}

extension EnvironmentValues {
    var panelTheme: PanelTheme {
        get { self[PanelThemeKey.self] }
        set { self[PanelThemeKey.self] = newValue }
    }
}

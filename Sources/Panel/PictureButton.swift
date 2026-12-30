import SwiftUI

/// A card with a picture and a name, used to pick a style or a logo.
struct PictureButton<Picture: View>: View {
    let title: String
    let isSelected: Bool
    let onSelect: () -> Void
    @ViewBuilder let picture: (_ isHovered: Bool) -> Picture

    @State private var isHovered = false
    @Environment(\.panelTheme) private var theme

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 3) {
                picture(isHovered)
                Text(title)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(theme.text)
                    .lineLimit(1)
            }
            .padding(6)
            .frame(maxWidth: .infinity)
            .background(isSelected ? theme.selectedCard : theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(outline)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var outline: some View {
        RoundedRectangle(cornerRadius: 10)
            .stroke(isSelected || isHovered ? theme.accent : theme.border, lineWidth: isSelected ? 2 : 1)
    }
}

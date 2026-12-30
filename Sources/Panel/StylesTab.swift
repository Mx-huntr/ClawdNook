import SwiftUI

/// The grid of all outfits. A click puts one on.
struct StylesTab: View {
    @ObservedObject var settings: PetSettings
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Outfit.all) { outfit in
                StyleButton(outfit: outfit, isSelected: outfit.id == settings.outfitID) {
                    settings.chooseOutfit(outfit)
                }
            }
        }
    }
}

private struct StyleButton: View {
    let outfit: Outfit
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        PictureButton(title: outfit.name, isSelected: isSelected, onSelect: onSelect) { isHovered in
            PetPreview(outfit: outfit, isAnimated: isHovered)
        }
    }
}

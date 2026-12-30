import SwiftUI

/// A pixel-perfect picture of an outfit. Moves only when `isAnimated` is true.
struct PetPreview: View {
    let outfit: Outfit
    var isAnimated = false

    @State private var startDate = Date()
    private let stillTime = 1.2

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 15, paused: !isAnimated)) { timeline in
            let time = isAnimated ? timeline.date.timeIntervalSince(startDate) : stillTime
            Image(decorative: PetImages.preview(of: outfit, time: max(0, time)), scale: 1)
                .resizable()
                .interpolation(.none)
                .aspectRatio(contentMode: .fit)
        }
        .onChange(of: isAnimated) { _ in startDate = Date() }
        .onChange(of: outfit.id) { _ in startDate = Date() }
    }
}

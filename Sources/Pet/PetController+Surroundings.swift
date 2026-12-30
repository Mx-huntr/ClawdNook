import AppKit

/// Screen edges, ground and Dock.
extension PetController {
    var windowSize: NSSize {
        NSSize(width: Double(PixelCanvas.width) * scale, height: Double(PixelCanvas.height) * scale)
    }

    var centerX: Double { position.x + windowSize.width / 2 }

    private var bodyCenter: NSPoint { NSPoint(x: centerX, y: position.y + 20 * scale) }

    // MARK: Screen

    var isOnAScreen: Bool {
        NSScreen.screens.contains { $0.frame.contains(bodyCenter) }
    }

    private var currentScreen: NSScreen? {
        let bodyCenter = self.bodyCenter
        func distance(to screen: NSScreen) -> Double {
            hypot(screen.frame.midX - bodyCenter.x, screen.frame.midY - bodyCenter.y)
        }
        return NSScreen.screens.first { $0.frame.contains(bodyCenter) }
            ?? NSScreen.screens.min { distance(to: $0) < distance(to: $1) }
    }

    /// From the real bottom of the screen up to the menu bar. The Dock is handled by `groundHeight`.
    var walkableArea: NSRect {
        guard let screen = currentScreen else { return NSRect(x: 0, y: 0, width: 1200, height: 800) }
        let visible = screen.visibleFrame
        return NSRect(x: visible.minX, y: screen.frame.minY, width: visible.width, height: visible.maxY - screen.frame.minY)
    }

    /// Rounds the size so that each canvas pixel covers whole screen pixels. Otherwise the drawing looks uneven.
    func fitScaleToScreen() {
        let density = Double(currentScreen?.backingScaleFactor ?? 2)
        let fittedScale = max(1, (settings.size * density).rounded() / density)
        guard fittedScale != scale || window.frame.size != windowSize else { return }

        let center = centerX
        scale = fittedScale
        position.x = center - windowSize.width / 2
        window.setFrame(NSRect(origin: position, size: windowSize), display: true)
    }

    /// The transparent sides of the window may leave the screen, but not the body.
    func clampedX(_ x: Double) -> Double {
        let margin = 16 * scale
        let area = walkableArea
        return min(max(x, area.minX - margin), area.maxX - windowSize.width + margin)
    }

    /// Keeps the feet above the bottom of the screen and the hat under the menu bar.
    func clampedY(_ y: Double) -> Double {
        let heightWithHat = 46 * scale
        let area = walkableArea
        return max(area.minY, min(y, area.maxY - heightWithHat))
    }

    func keepOnScreen() {
        position = NSPoint(x: clampedX(position.x), y: clampedY(position.y))
    }

    // MARK: Ground

    func isOverDock(_ x: Double) -> Bool {
        guard let dockFrame else { return false }
        let isOnThisScreen = walkableArea.contains(NSPoint(x: dockFrame.midX, y: dockFrame.midY))
        return isOnThisScreen && x > dockFrame.minX && x < dockFrame.maxX
    }

    /// Height of the ground below `x`: the bottom of the screen, the top of the Dock, or the foot of its icons.
    func groundHeight(at x: Double, onTopOfDock: Bool) -> Double {
        guard let dockFrame, isOverDock(x) else { return walkableArea.minY }
        return onTopOfDock ? dockFrame.maxY - 1 : dockFrame.minY + 7
    }

    /// Decides what happens where he was left: stand on the Dock, stay among the icons, float, or fall.
    func settle() {
        let isOverDock = self.isOverDock(centerX)
        let dockTop = groundHeight(at: centerX, onTopOfDock: true)
        isOnTopOfDock = isOverDock && (settings.home == .onTopOfDock || position.y > dockTop - 12)

        let isAmongIcons = isOverDock && !isOnTopOfDock
        let ground = groundHeight(at: centerX, onTopOfDock: isOnTopOfDock)
        let isInTheAir = !isAmongIcons && position.y > ground + 8 * scale

        if isInTheAir && settings.home.hasGravity {
            startFalling()
        } else {
            isFloating = isInTheAir
            enter(.resting)
        }
    }

    func markLanding() {
        lastLanding = CACurrentMediaTime()
    }
}

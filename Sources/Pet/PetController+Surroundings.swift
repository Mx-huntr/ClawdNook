import AppKit

extension PetController {
    var windowSize: NSSize {
        NSSize(width: Double(PixelCanvas.width) * scale, height: Double(PixelCanvas.height) * scale)
    }

    var centerX: Double { position.x + windowSize.width / 2 }

    private var bodyCenter: NSPoint { NSPoint(x: centerX, y: position.y + 20 * scale) }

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

    var walkableArea: NSRect {
        guard let screen = currentScreen else { return NSRect(x: 0, y: 0, width: 1200, height: 800) }
        let visible = screen.visibleFrame
        return NSRect(x: visible.minX, y: screen.frame.minY, width: visible.width, height: visible.maxY - screen.frame.minY)
    }

    func fitScaleToScreen() {
        let density = Double(currentScreen?.backingScaleFactor ?? 2)
        let fittedScale = max(1, (settings.size * density).rounded() / density)
        guard fittedScale != scale || window.frame.size != windowSize else { return }

        let center = centerX
        scale = fittedScale
        position.x = center - windowSize.width / 2
        window.setFrame(NSRect(origin: position, size: windowSize), display: true)
    }

    func clampedX(_ x: Double) -> Double {
        let margin = 16 * scale
        let area = walkableArea
        return min(max(x, area.minX - margin), area.maxX - windowSize.width + margin)
    }

    func clampedY(_ y: Double) -> Double {
        let heightWithHat = 46 * scale
        let area = walkableArea
        return max(area.minY, min(y, area.maxY - heightWithHat))
    }

    func keepOnScreen() {
        position = NSPoint(x: clampedX(position.x), y: clampedY(position.y))
    }

    func isOverDock(_ x: Double) -> Bool {
        guard let dockFrame else { return false }
        let isOnThisScreen = walkableArea.contains(NSPoint(x: dockFrame.midX, y: dockFrame.midY))
        return isOnThisScreen && x > dockFrame.minX && x < dockFrame.maxX
    }

    func groundHeight(at x: Double, onTopOfDock: Bool) -> Double {
        guard let dockFrame, isOverDock(x) else { return walkableArea.minY }
        return onTopOfDock ? dockFrame.maxY - 1 : dockFrame.minY + 7
    }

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

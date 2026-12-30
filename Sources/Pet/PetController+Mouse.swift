import AppKit

/// Clicks, dragging and looking at the mouse.
extension PetController {
    func connectMouse() {
        window.petView.onMouseDown = { [weak self] in self?.mouseDown() }
        window.petView.onMouseDragged = { [weak self] in self?.mouseDragged() }
        window.petView.onMouseUp = { [weak self] in self?.mouseUp(clickCount: $0) }
    }

    private func mouseDown() {
        if mode == .falling && isMouseOverParachute {
            popParachute()
            return
        }
        let mouse = NSEvent.mouseLocation
        isMouseDown = true
        grabOffset = NSPoint(x: mouse.x - position.x, y: mouse.y - position.y)
    }

    private func mouseDragged() {
        guard isMouseDown else { return }
        let mouse = NSEvent.mouseLocation
        let target = NSPoint(x: mouse.x - grabOffset.x, y: mouse.y - grabOffset.y)
        if mode != .held {
            // Ignores tiny movements, so a click is not mistaken for a drag.
            let distance = hypot(target.x - position.x, target.y - position.y)
            guard distance > 4 else { return }
            facesLeft = false
            enter(.held)
        }
        position = target
        position.y = clampedY(target.y)
        window.setFrameOrigin(position)
    }

    private func mouseUp(clickCount: Int) {
        // The click that popped the parachute is already handled.
        guard isMouseDown else { return }
        isMouseDown = false
        if mode == .held {
            drop()
        } else if mode == .plummeting || mode == .crashed {
            return
        } else if clickCount == 2 {
            settings.outfitID = settings.outfit.next.id
        } else {
            lastClick = CACurrentMediaTime()
        }
    }

    private func drop() {
        fitScaleToScreen()
        keepOnScreen()
        settle()
        if settings.home == .anywhere { settings.dropPosition = position }
    }

    /// Only Clawd's own pixels catch the mouse. Clicks around him go to the windows behind.
    func updateMouseTransparency() {
        guard !isMouseDown else { return }
        let shouldIgnoreMouse = !isMouseOverBody
        if window.ignoresMouseEvents != shouldIgnoreMouse { window.ignoresMouseEvents = shouldIgnoreMouse }
    }

    private var isMouseOverBody: Bool {
        let mouse = mouseOnCanvas
        // Two pixels of tolerance make him easier to grab.
        let tolerance = -2...2
        return tolerance.contains { dx in
            tolerance.contains { dy in canvas.isOpaque(mouse.column + dx, mouse.line + dy) }
        }
    }

    /// Everything above the ropes belongs to the canopy.
    private var isMouseOverParachute: Bool {
        mouseOnCanvas.line <= ParachuteRenderer.lowestLine
    }

    /// The canvas pixel under the mouse.
    private var mouseOnCanvas: (column: Int, line: Int) {
        let mouse = NSEvent.mouseLocation
        let frame = window.frame
        let column = Int(((mouse.x - frame.minX) / scale).rounded(.down))
        let line = PixelCanvas.height - 1 - Int(((mouse.y - frame.minY) / scale).rounded(.down))
        return (facesLeft ? PixelCanvas.width - 1 - column : column, line)
    }

    /// -1, 0 or 1 depending on which side of Clawd the mouse is. The drawing is mirrored when he faces left.
    var mouseGaze: Double {
        guard settings.eyesFollowMouse else { return 0 }
        let distance = NSEvent.mouseLocation.x - centerX
        if abs(distance) < 30 * scale { return 0 }
        let isOnTheLeft = distance < 0
        return isOnTheLeft == facesLeft ? 1 : -1
    }
}

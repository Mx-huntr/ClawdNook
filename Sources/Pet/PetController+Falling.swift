import Foundation

/// Coming down from the sky, gently or not.
extension PetController {
    // MARK: With a parachute

    /// Jumps from a random place at the top of the screen.
    func jumpWithParachute() {
        let area = walkableArea
        let lastX = max(area.minX, area.maxX - windowSize.width)
        position = NSPoint(x: Double.random(in: area.minX...lastX), y: area.maxY - windowSize.height)
        startFalling()
    }

    func startFalling() {
        facesLeft = false
        isFloating = false
        isOnTopOfDock = false
        flight = Flight()
        enter(.falling)
    }

    func fall(elapsed: Double) {
        let sideways = flight.horizontalSpeed(at: modeTime) * settings.windStrength
        let down = flight.verticalSpeed(at: modeTime) * settings.fallSpeed

        let wantedX = position.x + sideways * scale * elapsed
        position.x = clampedX(wantedX)
        if position.x != wantedX { flight.bounce(offEdge: wantedX > position.x ? 1 : -1) }
        position.y -= down * scale * elapsed

        let ground = groundHeight(at: centerX, onTopOfDock: true)
        if position.y <= ground { land(at: ground) }
    }

    private func land(at ground: Double) {
        touchDown(at: ground)
        markLanding()
        enter(.resting)
    }

    private func touchDown(at ground: Double) {
        position.y = ground
        isOnTopOfDock = isOverDock(centerX)
    }

    // MARK: Without a parachute

    /// The canopy loses its air and stops holding him.
    func popParachute() {
        enter(.plummeting)
    }

    func plummet(elapsed: Double) {
        // The canopy still slows him down a little at first.
        let freeFallTime = max(0, modeTime - 0.35)
        let speed = min(620, 25 + 420 * freeFallTime)
        position.y -= speed * scale * elapsed

        let ground = groundHeight(at: centerX, onTopOfDock: true)
        guard position.y <= ground else { return }
        touchDown(at: ground)
        enter(.crashed)
    }

    func recoverFromCrash() {
        guard !isMouseDown else { return }
        followGround()
        if animationTime >= CrashRenderer.duration { enter(.resting) }
    }
}

import Foundation

/// A jump between two points.
struct Hop {
    let start: NSPoint
    let end: NSPoint
    let duration = 0.55
}

/// Resting, walking and hopping. The falls are in `PetController+Falling.swift`.
extension PetController {
    func move(elapsed: Double) {
        switch mode {
        case .held: break
        case .resting: rest()
        case .walking: walk(elapsed: elapsed)
        case .hopping: continueHop()
        case .falling: fall(elapsed: elapsed)
        case .plummeting: plummet(elapsed: elapsed)
        case .crashed: recoverFromCrash()
        }
    }

    // MARK: Resting

    private func rest() {
        guard !isMouseDown else { return }
        if !isFloating { followGround() }
        if secondsUntilNextMove <= 0 { chooseNextMove() }
    }

    /// The Dock can be resized or hidden while he stands on it.
    func followGround() {
        position.x = clampedX(position.x)
        position.y = groundHeight(at: centerX, onTopOfDock: isOnTopOfDock)
    }

    private func chooseNextMove() {
        guard settings.walksAround, settings.outfit.canRoam else {
            secondsUntilNextMove = settings.restDuration
            return
        }
        if settings.outfit.id == Outfit.parachute.id && settings.home.hasGravity {
            jumpWithParachute()
        } else {
            startWalk()
        }
    }

    // MARK: Walking

    private func startWalk() {
        let range: ClosedRange<Double> = settings.outfit.glide != nil ? 200...600 : 80...380
        let distance = Double.random(in: range) * scale * (Bool.random() ? 1 : -1)

        var target = clampedX(position.x + distance)
        let isTooClose = abs(target - position.x) < 40 * scale
        if isTooClose { target = clampedX(position.x - distance) }
        guard abs(target - position.x) > 5 else {
            secondsUntilNextMove = settings.restDuration
            return
        }

        walkTarget = target
        enter(.walking)
        facesLeft = target < position.x
    }

    private func walk(elapsed: Double) {
        if !isFloating && startHopAtDockEdge() { return }

        let speed = settings.outfit.walkSpeed * settings.walkSpeed * scale * glideFactor
        let step = speed * elapsed
        let hasArrived = abs(walkTarget - position.x) <= step
        if hasArrived {
            position.x = walkTarget
        } else {
            position.x += facesLeft ? -step : step
        }
        if !isFloating { position.y = groundHeight(at: centerX, onTopOfDock: isOnTopOfDock) }
        if hasArrived { enter(.resting) }
    }

    /// Gliding outfits speed up and slow down gently. Walkers always keep the same pace.
    private var glideFactor: Double {
        guard settings.outfit.glide != nil else { return 1 }
        let start = 0.3 + modeTime * 1.2
        let end = 0.25 + abs(walkTarget - position.x) / (45 * scale)
        return min(1, start, end)
    }

    // MARK: Hopping

    /// Starts a jump when the next steps would cross an edge of the Dock. Returns false when there is nothing to cross.
    private func startHopAtDockEdge() -> Bool {
        let direction: Double = facesLeft ? -1 : 1
        let isOverDock = self.isOverDock(centerX)
        let willBeOverDock = self.isOverDock(centerX + direction * 16 * scale)
        guard isOverDock != willBeOverDock else { return false }

        let landingX = clampedX(position.x + direction * 38 * scale)
        let landingCenter = landingX + windowSize.width / 2
        guard self.isOverDock(landingCenter) == willBeOverDock else {
            // Not enough room on the other side: stop here.
            walkTarget = position.x
            return false
        }

        isOnTopOfDock = willBeOverDock && (settings.home == .onTopOfDock || Bool.random())
        let landingY = groundHeight(at: landingCenter, onTopOfDock: isOnTopOfDock)
        hop = Hop(start: position, end: NSPoint(x: landingX, y: landingY))
        enter(.hopping)
        return true
    }

    private func continueHop() {
        let amount = min(1, modeTime / hop.duration)
        let jumpHeight = max(18 * scale, abs(hop.end.y - hop.start.y) * 0.35)
        position.x = mix(hop.start.x, hop.end.x, amount)
        position.y = mix(hop.start.y, hop.end.y, amount) + arc(amount) * jumpHeight
        if amount >= 1 { finishHop() }
    }

    private func finishHop() {
        position = hop.end
        markLanding()
        let wentPastTarget = facesLeft ? walkTarget > position.x : walkTarget < position.x
        if wentPastTarget { walkTarget = position.x }
        enter(.walking)
    }
}

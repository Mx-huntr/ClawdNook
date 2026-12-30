import Foundation

/// Draws one complete image of Clawd for what he is currently doing.
struct PetRenderer {
    let canvas: PixelCanvas
    let outfit: Outfit
    let time: Double
    var reactions = BodyReactions()
    /// Sideways speed during a parachute descent, in canvas pixels per second.
    var wind: Double = 0

    private var body: BodyRenderer {
        BodyRenderer(canvas: canvas, outfit: outfit, time: time, reactions: reactions)
    }
    private var crash: CrashRenderer {
        CrashRenderer(canvas: canvas, body: body, hidesEyes: outfit.hidesEyes, time: time)
    }
    private var defaultEyes: Eyes { outfit.hidesEyes ? .hidden : .open }

    func draw(_ mode: PetMode) {
        canvas.clear()
        switch mode {
        case .resting: outfit.drawActivity(activity)
        case .walking: (outfit.drawTravel ?? drawWalk)(activity)
        case .hopping: (outfit.drawHop ?? drawHop)(activity)
        case .held: drawHeld()
        case .falling: drawFall()
        case .plummeting: crash.drawFall()
        case .crashed: crash.drawCrash()
        }
    }

    private var activity: Activity {
        Activity(canvas: canvas, time: time, drawBody: { body.draw($0) })
    }

    private func drawWalk(_ activity: Activity) {
        let phase = time * (6 + outfit.walkSpeed * 0.25)
        var pose = Pose()
        pose.gaze = 1
        pose.eyes = defaultEyes
        pose.walkPhase = phase
        pose.lift = abs(sin(phase)) * 1.4
        pose.leftHand = (-3, 1 + sin(phase) * 1.5)
        pose.rightHand = (1, 1 - sin(phase) * 1.5)
        body.draw(pose)
    }

    private func drawHop(_ activity: Activity) {
        var pose = Pose()
        pose.gaze = 1
        pose.eyes = outfit.hidesEyes ? .hidden : .happy
        pose.legSwing = 2
        pose.leftHand = (-4, -7)
        pose.rightHand = (2, -7)
        body.draw(pose)
    }

    /// Wriggling while the mouse holds him.
    private func drawHeld() {
        let wriggle = sin(time * 14) * 2
        var pose = Pose()
        pose.eyes = outfit.hidesEyes ? .hidden : .wide
        pose.legSwing = wriggle
        pose.leftHand = (-4, -7 + wriggle)
        pose.rightHand = (2, -7 - wriggle)
        body.draw(pose)
    }

    private func drawFall() {
        // The body trails behind the canopy when the wind pushes it.
        let lean = max(-1, min(1, wind / 45))
        var pose = Pose()
        pose.shift = -lean * 5
        pose.legSwing = sin(time * 3) * 1.5
        pose.leftHand = (-6, -8)
        pose.rightHand = (4, -8)
        if outfit.hidesEyes {
            pose.eyes = .hidden
        } else {
            pose.eyes = wrap(time, 5) > 3.4 ? .happy : .determined
        }
        let anchor = body.draw(pose)
        ParachuteRenderer(canvas: canvas).draw(above: anchor, sway: lean * 5)
    }
}

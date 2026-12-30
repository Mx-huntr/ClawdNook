import AppKit
import Combine

/// Brings Clawd to life: owns his state and updates it 30 times per second.
///
/// The logic is split by topic:
/// - `PetController+Movement.swift`: resting, walking, hopping
/// - `PetController+Falling.swift`: parachute, crash
/// - `PetController+Surroundings.swift`: screen edges, ground and Dock
/// - `PetController+Mouse.swift`: clicks and dragging
final class PetController {
    let settings: PetSettings
    let window = PetWindow()
    let canvas = PixelCanvas()

    // What he is doing
    var mode = PetMode.falling
    /// Seconds since the current mode started.
    var modeTime = 0.0
    /// Same as `modeTime`, but follows the animation speed setting.
    var animationTime = 0.0
    var secondsUntilNextMove = 0.0
    var secondsWithOutfit = 0.0

    // Where he is
    /// Bottom left corner of the window, in screen points.
    var position = NSPoint.zero
    /// Size of one canvas pixel, in screen points.
    var scale = 1.5
    var facesLeft = false
    /// True when the user left him in the air with `Home.anywhere`.
    var isFloating = false
    var isOnTopOfDock = false
    var dockFrame: NSRect?

    // Current movement
    var walkTarget = 0.0
    var hop = Hop(start: .zero, end: .zero)
    var flight = Flight()

    // Mouse
    var isMouseDown = false
    var grabOffset = NSPoint.zero
    var lastClick: Double?
    var lastLanding: Double?

    private var timer: Timer?
    private var tickCount = 0
    private var lastTick = CACurrentMediaTime()
    private var subscriptions = Set<AnyCancellable>()

    init(settings: PetSettings) {
        self.settings = settings
    }

    func start() {
        dockFrame = DockLocator.currentFrame()
        connectMouse()
        placeAtLaunch()
        observeSettings()
        window.orderFrontRegardless()

        let timer = Timer(timeInterval: 1.0 / 30, repeats: true) { [weak self] _ in self?.tick() }
        timer.tolerance = 0.005
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func placeAtLaunch() {
        fitScaleToScreen()
        if settings.home == .anywhere, let dropPosition = settings.dropPosition {
            position = dropPosition
            fitScaleToScreen()
            keepOnScreen()
            settle()
        } else {
            jumpWithParachute()
        }
    }

    // MARK: Settings

    private func observeSettings() {
        observe(settings.$outfitID.removeDuplicates().dropFirst()) { $0.outfitChanged() }
        observe(settings.$home.removeDuplicates().dropFirst()) { $0.homeChanged() }
        observe(settings.$restDuration.removeDuplicates().dropFirst()) { $0.restDurationChanged() }
        observe(NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)) { $0.screensChanged() }
        observe(settings.$isPetVisible.removeDuplicates()) { $0.updateVisibility() }
        observe(settings.$home.combineLatest(settings.$staysOnTop)) { $0.updateWindowLevel() }
    }

    /// Published values are sent just before they change, so the action waits for the next run loop turn.
    private func observe<P: Publisher>(_ publisher: P, action: @escaping (PetController) -> Void) where P.Failure == Never {
        publisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                action(self)
            }
            .store(in: &subscriptions)
    }

    private func outfitChanged() {
        secondsWithOutfit = 0
        let isBusy = mode != .resting && mode != .walking
        if settings.outfit.id == Outfit.parachute.id && settings.home.hasGravity {
            jumpWithParachute()
        } else if !isBusy {
            enter(.resting)
        }
    }

    private func homeChanged() {
        guard mode != .held else { return }
        if settings.home == .anywhere { settings.dropPosition = position }
        keepOnScreen()
        settle()
    }

    /// A shorter rest applies right away, not only after the current one.
    private func restDurationChanged() {
        secondsUntilNextMove = min(secondsUntilNextMove, settings.restDuration)
    }

    /// Brings him back when the screen he was on is unplugged or gets smaller.
    private func screensChanged() {
        dockFrame = DockLocator.currentFrame()
        guard mode != .held, !isOnAScreen else { return }
        keepOnScreen()
        settle()
    }

    private func updateVisibility() {
        if settings.isPetVisible {
            window.orderFrontRegardless()
        } else {
            window.orderOut(nil)
        }
    }

    private func updateWindowLevel() {
        window.setStaysOnTop(settings.home.hasGravity || settings.staysOnTop)
        updateVisibility()
    }

    // MARK: Updates

    func enter(_ newMode: PetMode) {
        mode = newMode
        modeTime = 0
        animationTime = 0
        if newMode == .resting { startResting() }
    }

    private func startResting() {
        if let glide = settings.outfit.glide {
            // He keeps gliding, and stops for a trick only one time out of four.
            let doesTrick = Int.random(in: 0..<4) == 0
            let duration = doesTrick ? glide.trickDuration : glide.brakeDuration
            secondsUntilNextMove = duration / settings.animationSpeed
        } else {
            facesLeft = false
            secondsUntilNextMove = settings.restDuration * Double.random(in: 0.7...1.3)
        }
    }

    private func tick() {
        let now = CACurrentMediaTime()
        let elapsed = min(0.1, now - lastTick)
        lastTick = now
        tickCount += 1
        guard settings.isPetVisible else { return }

        if tickCount % 30 == 0 { dockFrame = DockLocator.currentFrame() }
        if mode != .held { fitScaleToScreen() }

        advanceClocks(by: elapsed)
        move(elapsed: elapsed)
        changeOutfitIfNeeded()
        window.setFrameOrigin(NSPoint(x: position.x.rounded(), y: position.y.rounded()))
        updateMouseTransparency()

        // Pixel art looks right at 15 images per second, while the window itself moves at 30.
        if tickCount % 2 == 0 { redraw(now: now) }
    }

    private func advanceClocks(by elapsed: Double) {
        let isWalkingOnFeet = mode == .walking && settings.outfit.glide == nil
        let legSpeed = isWalkingOnFeet ? settings.walkSpeed : 1
        modeTime += elapsed
        animationTime += elapsed * settings.animationSpeed * legSpeed
        secondsWithOutfit += elapsed
        if mode == .resting && !isMouseDown { secondsUntilNextMove -= elapsed }
    }

    private func changeOutfitIfNeeded() {
        let isTimeToChange = secondsWithOutfit > settings.outfitInterval
        guard settings.changesOutfit, isTimeToChange, mode == .resting, !isMouseDown else { return }
        secondsWithOutfit = 0
        settings.outfitID = settings.outfit.next.id
    }

    private func redraw(now: Double) {
        let reactions = BodyReactions(
            mouseGaze: mouseGaze,
            secondsSinceClick: lastClick.map { now - $0 },
            secondsSinceLanding: lastLanding.map { now - $0 }
        )
        let wind = mode == .falling ? flight.horizontalSpeed(at: modeTime) * settings.windStrength : 0
        PetRenderer(canvas: canvas, outfit: settings.outfit, time: animationTime, reactions: reactions, wind: wind).draw(mode)
        window.petView.show(canvas.makeImage(mirrored: facesLeft))
    }
}

/// The original value of every setting. Change them here.
enum Default {
    static let home = Home.dock

    static let walksAround = true
    static let walkSpeed = 1.0
    static let restDuration = 20.0

    static let fallSpeed = 1.0
    static let windStrength = 1.0

    static let changesOutfit = true
    static let outfitInterval = 75.0

    static let size = 1.5
    static let animationSpeed = 1.0
    static let eyesFollowMouse = true
    static let staysOnTop = true
}

/// Groups of settings that can go back to their default values together.
/// The current style, the logo and the light or dark look are never reset.
enum SettingsSection: CaseIterable {
    case home, walking, parachute, styleChanges, display
}

extension PetSettings {
    func reset(_ section: SettingsSection) {
        switch section {
        case .home:
            home = Default.home
        case .walking:
            walksAround = Default.walksAround
            walkSpeed = Default.walkSpeed
            restDuration = Default.restDuration
        case .parachute:
            fallSpeed = Default.fallSpeed
            windStrength = Default.windStrength
        case .styleChanges:
            changesOutfit = Default.changesOutfit
            outfitInterval = Default.outfitInterval
        case .display:
            size = Default.size
            animationSpeed = Default.animationSpeed
            eyesFollowMouse = Default.eyesFollowMouse
            staysOnTop = Default.staysOnTop
            isPetVisible = true
        }
    }

    func isDefault(_ section: SettingsSection) -> Bool {
        switch section {
        case .home:
            return home == Default.home
        case .walking:
            return walksAround == Default.walksAround
                && isSame(walkSpeed, Default.walkSpeed)
                && isSame(restDuration, Default.restDuration)
        case .parachute:
            return isSame(fallSpeed, Default.fallSpeed) && isSame(windStrength, Default.windStrength)
        case .styleChanges:
            return changesOutfit == Default.changesOutfit && isSame(outfitInterval, Default.outfitInterval)
        case .display:
            return isSame(size, Default.size)
                && isSame(animationSpeed, Default.animationSpeed)
                && eyesFollowMouse == Default.eyesFollowMouse
                && staysOnTop == Default.staysOnTop
                && isPetVisible
        }
    }

    func resetAll() {
        SettingsSection.allCases.forEach(reset)
    }

    var isEverythingDefault: Bool {
        SettingsSection.allCases.allSatisfy(isDefault)
    }

    /// Sliders produce values like 0.30000000000000004, so numbers are compared with a small tolerance.
    private func isSame(_ value: Double, _ defaultValue: Double) -> Bool {
        abs(value - defaultValue) < 0.001
    }
}

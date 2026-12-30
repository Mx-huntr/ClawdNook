import Foundation

/// Where Clawd settles when nobody is holding him.
enum Home: String, CaseIterable, Identifiable {
    case dock, onTopOfDock = "above", anywhere = "free"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .dock: return "On or inside the Dock"
        case .onTopOfDock: return "Only on top of the Dock"
        case .anywhere: return "Wherever I drop him"
        }
    }
    /// Whether he falls back down when released in the air.
    var hasGravity: Bool { self != .anywhere }
}

/// The two looks of the control panel.
enum Appearance: String, CaseIterable, Identifiable {
    case light, dark

    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}

/// Every preference of the app. Each change is saved immediately.
final class PetSettings: ObservableObject {
    private let store: UserDefaults

    // Style
    @Published var outfitID: String { didSet { store.set(outfitID, forKey: Key.outfitID) } }
    @Published var changesOutfit: Bool { didSet { store.set(changesOutfit, forKey: Key.changesOutfit) } }
    @Published var outfitInterval: Double { didSet { store.set(outfitInterval, forKey: Key.outfitInterval) } }

    // Movement
    @Published var home: Home { didSet { store.set(home.rawValue, forKey: Key.home) } }
    @Published var walksAround: Bool { didSet { store.set(walksAround, forKey: Key.walksAround) } }
    @Published var walkSpeed: Double { didSet { store.set(walkSpeed, forKey: Key.walkSpeed) } }
    @Published var restDuration: Double { didSet { store.set(restDuration, forKey: Key.restDuration) } }
    @Published var fallSpeed: Double { didSet { store.set(fallSpeed, forKey: Key.fallSpeed) } }
    @Published var windStrength: Double { didSet { store.set(windStrength, forKey: Key.windStrength) } }

    // Display
    @Published var size: Double { didSet { store.set(size, forKey: Key.size) } }
    @Published var animationSpeed: Double { didSet { store.set(animationSpeed, forKey: Key.animationSpeed) } }
    @Published var eyesFollowMouse: Bool { didSet { store.set(eyesFollowMouse, forKey: Key.eyesFollowMouse) } }
    @Published var staysOnTop: Bool { didSet { store.set(staysOnTop, forKey: Key.staysOnTop) } }
    @Published var logoID: String { didSet { store.set(logoID, forKey: Key.logoID) } }
    @Published var appearance: Appearance { didSet { store.set(appearance.rawValue, forKey: Key.appearance) } }

    /// Not saved: Clawd always comes back when the app starts.
    @Published var isPetVisible = true

    /// The last place he was dropped, used with `Home.anywhere`.
    var dropPosition: CGPoint? {
        get { store.string(forKey: Key.dropPosition).map { NSPointFromString($0) } }
        set { store.set(newValue.map { NSStringFromPoint($0) }, forKey: Key.dropPosition) }
    }

    var outfit: Outfit { Outfit.withID(outfitID) }
    var logo: AppLogo { AppLogo.withID(logoID) }

    init(store: UserDefaults = .standard) {
        self.store = store
        store.register(defaults: Self.defaultValues)
        outfitID = store.string(forKey: Key.outfitID) ?? Outfit.clawd.id
        changesOutfit = store.bool(forKey: Key.changesOutfit)
        outfitInterval = store.double(forKey: Key.outfitInterval)
        home = Home(rawValue: store.string(forKey: Key.home) ?? "") ?? .dock
        walksAround = store.bool(forKey: Key.walksAround)
        walkSpeed = store.double(forKey: Key.walkSpeed)
        restDuration = store.double(forKey: Key.restDuration)
        fallSpeed = store.double(forKey: Key.fallSpeed)
        windStrength = store.double(forKey: Key.windStrength)
        size = store.double(forKey: Key.size)
        animationSpeed = store.double(forKey: Key.animationSpeed)
        eyesFollowMouse = store.bool(forKey: Key.eyesFollowMouse)
        staysOnTop = store.bool(forKey: Key.staysOnTop)
        logoID = store.string(forKey: Key.logoID) ?? AppLogo.standard.id
        appearance = Appearance(rawValue: store.string(forKey: Key.appearance) ?? "") ?? Self.systemAppearance
    }

    /// Picking a style by hand means keeping it, so the automatic change stops.
    func chooseOutfit(_ outfit: Outfit) {
        changesOutfit = false
        outfitID = outfit.id
    }

    private static var systemAppearance: Appearance {
        UserDefaults.standard.string(forKey: "AppleInterfaceStyle") == "Dark" ? .dark : .light
    }

    // MARK: Storage

    private enum Key {
        static let outfitID = "outfit"
        static let changesOutfit = "autoOutfit"
        static let outfitInterval = "outfitInterval"
        static let home = "home"
        static let walksAround = "roam"
        static let walkSpeed = "walkSpeed"
        static let restDuration = "restDuration"
        static let fallSpeed = "fallSpeed"
        static let windStrength = "windStrength"
        static let size = "petSize"
        static let animationSpeed = "animationSpeed"
        static let eyesFollowMouse = "eyesFollowMouse"
        static let staysOnTop = "onTop"
        static let logoID = "logo"
        static let appearance = "appearance"
        static let dropPosition = "spot"
    }

    private static let defaultValues: [String: Any] = [
        Key.outfitID: Outfit.breakTime.id,
        Key.changesOutfit: Default.changesOutfit,
        Key.outfitInterval: Default.outfitInterval,
        Key.home: Default.home.rawValue,
        Key.walksAround: Default.walksAround,
        Key.walkSpeed: Default.walkSpeed,
        Key.restDuration: Default.restDuration,
        Key.fallSpeed: Default.fallSpeed,
        Key.windStrength: Default.windStrength,
        Key.size: Default.size,
        Key.animationSpeed: Default.animationSpeed,
        Key.eyesFollowMouse: Default.eyesFollowMouse,
        Key.staysOnTop: Default.staysOnTop,
    ]
}

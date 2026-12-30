import Foundation

/// One parachute descent. The random values make every trajectory different.
/// Speeds are in canvas pixels per second.
struct Flight {
    private var drift = Double.random(in: 5...26) * (Bool.random() ? 1 : -1)
    private let fallSpeed = Double.random(in: 32...54)

    private let swingStrength = Double.random(in: 5...30)
    private let swingRate = Double.random(in: 0.8...2.2)
    private let swingStart = Double.random(in: 0...(2 * .pi))

    private let gustStrength = Double.random(in: 0...26)
    private let gustRate = Double.random(in: 0.25...0.7)
    private let gustStart = Double.random(in: 0...(2 * .pi))

    func horizontalSpeed(at time: Double) -> Double {
        let swing = swingStrength * sin(time * swingRate + swingStart)
        let gust = gustStrength * sin(time * gustRate + gustStart)
        return drift + swing + gust
    }

    func verticalSpeed(at time: Double) -> Double {
        fallSpeed * (1 + 0.25 * sin(time * swingRate * 2 + swingStart))
    }

    /// Turns around at the edge of the screen. `direction` is the blocked side: -1 or 1.
    mutating func bounce(offEdge direction: Double) {
        drift = -direction * abs(drift)
    }
}

import Foundation

// Small math helpers shared by the drawings and the movement code.

/// Wraps `value` into the range 0..<`length`, even when it is negative.
func wrap(_ value: Double, _ length: Double) -> Double {
    let remainder = value.truncatingRemainder(dividingBy: length)
    return remainder < 0 ? remainder + length : remainder
}

/// How far `time` is between `start` and `end`, clamped to 0...1.
func progress(_ time: Double, from start: Double, to end: Double) -> Double {
    min(1, max(0, (time - start) / (end - start)))
}

/// Linear interpolation from `a` to `b`.
func mix(_ a: Double, _ b: Double, _ amount: Double) -> Double {
    a + (b - a) * amount
}

/// Turns a linear 0...1 progress into one that starts and stops gently.
func smooth(_ amount: Double) -> Double {
    amount * amount * (3 - 2 * amount)
}

/// Rises from 0 to 1 and falls back to 0: the shape of a jump.
func arc(_ amount: Double) -> Double {
    4 * amount * (1 - amount)
}

/// Index of the current image in an animation running at `rate` images per second.
func frame(_ time: Double, rate: Double) -> Int {
    Int(time * rate)
}

/// A stable "random" number in 0..<1: the same inputs always give the same result.
func pseudoRandom(_ index: Int, _ salt: Int = 0) -> Double {
    var bits = UInt64(bitPattern: Int64(index &* 7919 &+ salt &* 104729 &+ 17))
    bits = (bits ^ (bits >> 30)) &* 0xbf58476d1ce4e5b9
    bits = (bits ^ (bits >> 27)) &* 0x94d049bb133111eb
    bits ^= bits >> 31
    return Double(bits % 100_000) / 100_000
}

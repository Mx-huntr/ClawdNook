import Foundation

// Small math helpers shared by the drawings and the movement code.

func wrap(_ value: Double, _ length: Double) -> Double {
    let remainder = value.truncatingRemainder(dividingBy: length)
    return remainder < 0 ? remainder + length : remainder
}

func progress(_ time: Double, from start: Double, to end: Double) -> Double {
    min(1, max(0, (time - start) / (end - start)))
}

func mix(_ a: Double, _ b: Double, _ amount: Double) -> Double {
    a + (b - a) * amount
}

func smooth(_ amount: Double) -> Double {
    amount * amount * (3 - 2 * amount)
}

func arc(_ amount: Double) -> Double {
    4 * amount * (1 - amount)
}

func frame(_ time: Double, rate: Double) -> Int {
    Int(time * rate)
}

func pseudoRandom(_ index: Int, _ salt: Int = 0) -> Double {
    var bits = UInt64(bitPattern: Int64(index &* 7919 &+ salt &* 104729 &+ 17))
    bits = (bits ^ (bits >> 30)) &* 0xbf58476d1ce4e5b9
    bits = (bits ^ (bits >> 27)) &* 0x94d049bb133111eb
    bits ^= bits >> 31
    return Double(bits % 100_000) / 100_000
}

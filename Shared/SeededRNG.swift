// Copyright © 2026 Josh Adams. All rights reserved.

/// SplitMix64, whose outputs for a seed are the same in every process, on every device, and for
/// all time, which `DailyChallengeTests` pins.
struct SeededRNG: RandomNumberGenerator {
  var state: UInt64

  init(seed: UInt64) {
    state = seed
  }

  mutating func next() -> UInt64 {
    state &+= 0x9E37_79B9_7F4A_7C15
    var z = state
    z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
    z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
    return z ^ (z >> 31)
  }
}

// The standard library's `Int.random(in:using:)`, `randomElement(using:)`, and
// `shuffled(using:)` do not document how they use the generator, so a new toolchain could change
// which questions a seed draws. A daily challenge must ask the same questions on every device on
// the same date, so its draw samples with these, whose use of `next()` is fixed here.
extension RandomNumberGenerator {
  /// A number below `bound`, without the modulo bias that `next() % bound` has. Zero for a bound
  /// of zero.
  nonisolated mutating func stableNumber(below bound: UInt64) -> UInt64 {
    guard bound > 0 else {
      return 0
    }
    // 2⁶⁴ mod bound. Rejecting the outputs below it leaves a count of outputs that `bound`
    // divides exactly, so each remainder is equally likely.
    let threshold = (0 &- bound) % bound
    var value = next()
    while value < threshold {
      value = next()
    }
    return value % bound
  }
}

extension Int {
  /// The lower bound for an empty range, where the standard library's `random(in:)` traps.
  nonisolated static func stableRandom(in range: Range<Int>, using generator: inout some RandomNumberGenerator) -> Int {
    guard !range.isEmpty else {
      return range.lowerBound
    }
    let span = UInt64(bitPattern: Int64(range.upperBound &- range.lowerBound))
    return range.lowerBound &+ Int(truncatingIfNeeded: generator.stableNumber(below: span))
  }

  nonisolated static func stableRandom(in range: ClosedRange<Int>, using generator: inout some RandomNumberGenerator) -> Int {
    guard range.upperBound < Int.max else {
      return range.lowerBound
    }
    return stableRandom(in: range.lowerBound..<(range.upperBound + 1), using: &generator)
  }
}

extension Collection {
  nonisolated func stableRandomElement(using generator: inout some RandomNumberGenerator) -> Element? {
    guard !isEmpty else {
      return nil
    }
    return self[index(startIndex, offsetBy: Int.stableRandom(in: 0..<count, using: &generator))]
  }
}

extension Sequence {
  /// Fisher–Yates, from the last element down.
  nonisolated func stableShuffled(using generator: inout some RandomNumberGenerator) -> [Element] {
    var elements = Array(self)
    guard elements.count > 1 else {
      return elements
    }
    for last in stride(from: elements.count - 1, to: 0, by: -1) {
      elements.swapAt(last, Int.stableRandom(in: 0...last, using: &generator))
    }
    return elements
  }
}

// Copyright © 2026 Josh Adams. All rights reserved.

/// The letters a learner without a German keyboard cannot type, and the two ways of writing each
/// without it. Grading, the slip check, the correction, and search each fold these letters by
/// their own rule, on purpose, but all from these maps.
nonisolated enum Umlaut {
  /// ä, ö, and ü as German writes them without the dots: Mueller for Müller. A spelling.
  static let digraphs: [Character: String] = ["ä": "ae", "ö": "oe", "ü": "ue"]

  /// ä, ö, and ü with the dots left off. A misspelling, which only search and the slip check
  /// forgive.
  static let bareVowels: [Character: Character] = ["ä": "a", "ö": "o", "ü": "u"]

  /// ß as Switzerland writes it, and as a keyboard without the letter does.
  static let sharpSSpelling = "ss"

  /// The digraph of an umlaut, in its case: AE for Ä, which the conjugator writes when ablaut
  /// made the umlaut.
  static func digraph(of character: Character) -> String? {
    guard let lowered = character.lowercased().first, let digraph = digraphs[lowered] else {
      return nil
    }
    return character.isUppercase ? digraph.uppercased() : digraph
  }
}

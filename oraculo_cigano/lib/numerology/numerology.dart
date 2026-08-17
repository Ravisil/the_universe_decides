/// Numerology used by the app, kept as pure functions so every number a
/// reading shows can be recomputed and checked by hand.
///
/// Two independent reduction rules live here, and mixing them up would be a
/// real bug:
///
/// * [reduceToDigit] is Pythagorean numerology's own rule — reduce to 1..9,
///   preserving the master numbers 11 and 22.
/// * [reduceToDeck] is the rule printed in the deck's manual for the Síntese
///   card of the Mandala Cigana: "caso o resultado obtido seja maior do que 36,
///   soma-se os algarismos deste resultado". It reduces to 1..36, not 1..9.
library;

/// Number of cards in the Baralho Cigano.
const int kDeckSize = 36;

/// Pythagorean values: A–I = 1–9, J–R = 1–9, S–Z = 1–8.
int letterValue(String letter) {
  final normalized = _foldDiacritics(letter.toUpperCase());
  if (normalized.isEmpty) return 0;
  final code = normalized.codeUnitAt(0);
  if (code < 0x41 || code > 0x5A) return 0;
  return (code - 0x41) % 9 + 1;
}

const _vowels = {'A', 'E', 'I', 'O', 'U'};

/// Whether [letter] counts as a vowel for the Motivação calculation.
///
/// Y is treated as a consonant. Classic numerology switches on whether Y acts
/// as a vowel in the word, which is ambiguous and unstable across the
/// Portuguese/foreign name mix this app sees, so the app commits to one rule
/// and states it rather than guessing per name.
bool isVowel(String letter) => _vowels.contains(_foldDiacritics(letter.toUpperCase()));

/// Maps accented Latin letters onto their base letter, so "JOSÉ" and "JOSE"
/// score identically and "AÇÃO" scores as "ACAO".
String _foldDiacritics(String input) {
  const from = 'ÁÀÂÄÃÅÉÈÊËÍÌÎÏÓÒÔÖÕÚÙÛÜÇÑÝ';
  const to = 'AAAAAAEEEEIIIIOOOOOUUUUCNY';
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    final index = from.indexOf(char);
    buffer.write(index >= 0 ? to[index] : char);
  }
  return buffer.toString();
}

/// Only the letters of [name], accents folded, everything else dropped.
String nameLetters(String name) {
  final folded = _foldDiacritics(name.toUpperCase());
  return folded.split('').where((c) {
    final code = c.codeUnitAt(0);
    return code >= 0x41 && code <= 0x5A;
  }).join();
}

/// Raw (unreduced) sum of every letter in [name].
int nameSum(String name) =>
    nameLetters(name).split('').fold(0, (sum, c) => sum + letterValue(c));

/// Raw sum of the vowels only — the Motivação / Soul Urge input.
int vowelSum(String name) => nameLetters(name)
    .split('')
    .where(isVowel)
    .fold(0, (sum, c) => sum + letterValue(c));

/// Raw sum of the consonants only — the Impressão / Personality input.
int consonantSum(String name) => nameLetters(name)
    .split('')
    .where((c) => !isVowel(c))
    .fold(0, (sum, c) => sum + letterValue(c));

/// Raw sum of every digit in a birth date.
int birthDateSum(DateTime birthDate) {
  final digits = '${birthDate.day}${birthDate.month}${birthDate.year}';
  return digits.split('').fold(0, (sum, c) => sum + int.parse(c));
}

/// Pythagorean reduction to 1..9, preserving the master numbers 11 and 22.
///
/// Returns 0 for a non-positive input so an empty name yields no number rather
/// than a misleading 9.
int reduceToDigit(int value) {
  if (value <= 0) return 0;
  var current = value;
  while (current > 9 && current != 11 && current != 22) {
    current = _sumDigits(current);
  }
  return current;
}

/// The deck manual's reduction: sum the digits until the value fits 1..36.
///
/// Worked example from the manual: 17+20+15+24 = 66 -> 6+6 = 12.
int reduceToDeck(int value) {
  if (value <= 0) return 0;
  var current = value;
  while (current > kDeckSize) {
    current = _sumDigits(current);
  }
  return current;
}

int _sumDigits(int value) =>
    value.abs().toString().split('').fold(0, (sum, c) => sum + int.parse(c));

/// The querent's identity, as the app persists it.
class Querent {
  const Querent({
    required this.birthName,
    required this.fullName,
    required this.birthDate,
  });

  /// Name given at birth — the traditional input for Expressão.
  final String birthName;

  /// Name currently in use, which may differ from [birthName].
  final String fullName;

  final DateTime birthDate;

  bool get isComplete =>
      nameLetters(birthName).isNotEmpty &&
      nameLetters(fullName).isNotEmpty;
}

/// Every number derived from a [Querent], with the raw sums kept alongside the
/// reduced values so the UI can show the actual arithmetic instead of asking
/// the user to trust it.
class NumerologyProfile {
  const NumerologyProfile({
    required this.lifePathRaw,
    required this.lifePath,
    required this.expressionRaw,
    required this.expression,
    required this.soulRaw,
    required this.soul,
    required this.personalityRaw,
    required this.personality,
    required this.birthCard,
    required this.cutIndex,
  });

  /// Caminho de Vida — from the birth date.
  final int lifePathRaw;
  final int lifePath;

  /// Expressão — every letter of the birth name.
  final int expressionRaw;
  final int expression;

  /// Motivação — the vowels of the birth name.
  final int soulRaw;
  final int soul;

  /// Impressão — the consonants of the name in use.
  final int personalityRaw;
  final int personality;

  /// Carta de Nascimento: a card in 1..36 that never changes for this person.
  ///
  /// Derived only from the name and the birth date, so it needs no entropy at
  /// all — asking RANDOM.ORG for it would be dishonest, since the answer is
  /// fixed the moment the person was born and named.
  final int birthCard;

  /// Where this person cuts the shuffled deck, in 0..35.
  ///
  /// Rotating a uniformly random permutation by a fixed offset leaves it
  /// uniformly random, so the cut adds no entropy — exactly like cutting a
  /// physically shuffled deck. What it does buy is that two people cutting the
  /// same shuffle receive different cards.
  final int cutIndex;

  static const empty = NumerologyProfile(
    lifePathRaw: 0,
    lifePath: 0,
    expressionRaw: 0,
    expression: 0,
    soulRaw: 0,
    soul: 0,
    personalityRaw: 0,
    personality: 0,
    birthCard: 0,
    cutIndex: 0,
  );

  bool get isEmpty => birthCard == 0;
}

/// Computes the full profile for [querent].
NumerologyProfile profileFor(Querent querent) {
  if (!querent.isComplete) {
    return NumerologyProfile.empty;
  }

  final lifePathRaw = birthDateSum(querent.birthDate);
  final expressionRaw = nameSum(querent.birthName);
  final soulRaw = vowelSum(querent.birthName);
  final personalityRaw = consonantSum(querent.fullName);

  // The birth card uses the deck's own reduction so it lands on a real card,
  // and combines who the person is (name) with when they arrived (date).
  final birthCard = reduceToDeck(expressionRaw + lifePathRaw);

  // The cut folds in every number so a change to any single input moves it.
  final cutIndex =
      (expressionRaw + soulRaw + personalityRaw + lifePathRaw) % kDeckSize;

  return NumerologyProfile(
    lifePathRaw: lifePathRaw,
    lifePath: reduceToDigit(lifePathRaw),
    expressionRaw: expressionRaw,
    expression: reduceToDigit(expressionRaw),
    soulRaw: soulRaw,
    soul: reduceToDigit(soulRaw),
    personalityRaw: personalityRaw,
    personality: reduceToDigit(personalityRaw),
    birthCard: birthCard,
    cutIndex: cutIndex,
  );
}

/// The Síntese card of the Mandala Cigana: the drawn card numbers summed and
/// reduced by the manual's rule.
int synthesisCard(Iterable<int> drawnCardNumbers) =>
    reduceToDeck(drawnCardNumbers.fold(0, (sum, n) => sum + n));

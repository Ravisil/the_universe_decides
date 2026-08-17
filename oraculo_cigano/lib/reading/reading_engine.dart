import '../numerology/numerology.dart';
import '../services/random_org_service.dart';
import '../spreads/spread.dart';

/// One card resolved into one slot of a spread.
class DrawnCard {
  const DrawnCard({
    required this.position,
    required this.cardNumber,
    required this.fromSynthesis,
  });

  final SpreadPosition position;

  /// 1..36.
  final int cardNumber;

  /// True when this slot was computed from the other cards rather than drawn.
  final bool fromSynthesis;
}

/// A complete, auditable reading.
///
/// Everything needed to re-derive the result by hand is kept: the shuffle that
/// came back from RANDOM.ORG, where the querent cut it, and the arithmetic
/// behind any synthesis slot. A reading the user cannot check is a reading the
/// app is asking to be trusted on faith, which is the opposite of the point.
class Reading {
  const Reading({
    required this.spread,
    required this.cards,
    required this.source,
    required this.permutation,
    required this.cutIndex,
    required this.synthesisSum,
    required this.drawnAt,
  });

  final Spread spread;
  final List<DrawnCard> cards;

  /// Whether the shuffle came from atmospheric noise or the local fallback.
  final EntropySource source;

  /// The full 36-card shuffle this reading was cut from.
  final List<int> permutation;

  /// Where the querent cut it, 0..35.
  final int cutIndex;

  /// Raw sum behind the Síntese slot, or null when the spread has none.
  final int? synthesisSum;

  final DateTime drawnAt;

  bool get isTrueRandom => source == EntropySource.randomOrg;

  /// The card numbers actually drawn, in order, excluding computed slots.
  List<int> get drawnNumbers => cards
      .where((c) => !c.fromSynthesis)
      .map((c) => c.cardNumber)
      .toList(growable: false);
}

/// Rotates [permutation] left by [cutIndex] — the deck being cut.
///
/// Kept separate and public because this is the one step that joins the two
/// halves of the algorithm, and it is worth being able to test in isolation.
List<int> cutDeck(List<int> permutation, int cutIndex) {
  if (permutation.isEmpty) return const [];
  final offset = cutIndex % permutation.length;
  return [
    ...permutation.sublist(offset),
    ...permutation.sublist(0, offset),
  ];
}

/// Builds a reading from a shuffle and a cut.
///
/// Pure: no network, no clock beyond [drawnAt], so the whole draw is
/// reproducible in tests from a fixed permutation.
///
/// Throws [ArgumentError] when [permutation] cannot supply the spread.
Reading buildReading({
  required Spread spread,
  required List<int> permutation,
  required int cutIndex,
  required EntropySource source,
  required DateTime drawnAt,
}) {
  if (permutation.length < spread.drawCount) {
    throw ArgumentError(
      'permutation of ${permutation.length} cannot fill '
      '${spread.drawCount} slots of ${spread.name}',
    );
  }

  final cut = cutDeck(permutation, cutIndex);
  final drawn = cut.take(spread.drawCount).toList(growable: false);

  int? synthesisSum;
  final cards = <DrawnCard>[];
  var next = 0;
  for (final position in spread.positions) {
    if (position.isSynthesis) {
      // The manual computes this slot from the cards already on the table. It
      // can legitimately land on a card that is already in the spread, which
      // the tradition reads as that card being underlined rather than as a
      // collision to be corrected.
      synthesisSum = drawn.fold<int>(0, (sum, n) => sum + n);
      cards.add(
        DrawnCard(
          position: position,
          cardNumber: synthesisCard(drawn),
          fromSynthesis: true,
        ),
      );
      continue;
    }
    cards.add(
      DrawnCard(
        position: position,
        cardNumber: drawn[next],
        fromSynthesis: false,
      ),
    );
    next++;
  }

  return Reading(
    spread: spread,
    cards: cards,
    source: source,
    permutation: List<int>.unmodifiable(permutation),
    cutIndex: cutIndex % kDeckSize,
    synthesisSum: synthesisSum,
    drawnAt: drawnAt,
  );
}

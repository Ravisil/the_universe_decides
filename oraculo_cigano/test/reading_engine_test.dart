import 'package:flutter_test/flutter_test.dart';
import 'package:oraculo_cigano/numerology/numerology.dart';
import 'package:oraculo_cigano/reading/reading_engine.dart';
import 'package:oraculo_cigano/services/random_org_service.dart';
import 'package:oraculo_cigano/spreads/spread.dart';

/// 1..36 in order — a stand-in for a shuffle, so positions are easy to assert.
final _ordered = List<int>.generate(36, (i) => i + 1);

Reading _read(Spread spread, {int cut = 0, List<int>? permutation}) =>
    buildReading(
      spread: spread,
      permutation: permutation ?? _ordered,
      cutIndex: cut,
      source: EntropySource.randomOrg,
      drawnAt: DateTime(2026, 8, 17),
    );

void main() {
  group('cutDeck', () {
    test('a zero cut leaves the deck untouched', () {
      expect(cutDeck(_ordered, 0), _ordered);
    });

    test('rotates left by the cut index', () {
      expect(cutDeck([1, 2, 3, 4, 5], 2), [3, 4, 5, 1, 2]);
    });

    test('wraps a cut past the end', () {
      expect(cutDeck([1, 2, 3, 4, 5], 7), [3, 4, 5, 1, 2]);
    });

    test('preserves the multiset — no card is lost or duplicated', () {
      for (var cut = 0; cut < 36; cut++) {
        final cutted = cutDeck(_ordered, cut);
        expect(cutted.length, 36);
        expect(cutted.toSet().length, 36);
      }
    });

    test('handles an empty deck', () {
      expect(cutDeck(const [], 3), isEmpty);
    });
  });

  group('buildReading', () {
    test('fills every position of the spread', () {
      for (final spread in allSpreads) {
        final reading = _read(spread);
        expect(reading.cards.length, spread.length, reason: spread.name);
        for (final drawn in reading.cards) {
          expect(drawn.cardNumber, inInclusiveRange(1, kDeckSize));
        }
      }
    });

    test('drawn cards are always distinct', () {
      for (final spread in allSpreads) {
        for (var cut = 0; cut < 36; cut++) {
          final reading = _read(spread, cut: cut);
          final drawn = reading.drawnNumbers;
          expect(
            drawn.toSet().length,
            drawn.length,
            reason: '${spread.name} at cut $cut repeated a card',
          );
        }
      }
    });

    test('takes cards from the cut position onward', () {
      final reading = _read(jogadaDoDestino, cut: 5);
      expect(reading.drawnNumbers, [6, 7, 8]);
    });

    test('a different cut yields a different reading from the same shuffle', () {
      final a = _read(seteCartas, cut: 0).drawnNumbers;
      final b = _read(seteCartas, cut: 4).drawnNumbers;
      expect(a, isNot(b));
    });

    test('records the cut, normalised into 0..35', () {
      expect(_read(jogadaDoDestino, cut: 40).cutIndex, 4);
    });

    test('keeps the full shuffle for auditing', () {
      final reading = _read(jogadaDoDestino);
      expect(reading.permutation, _ordered);
      expect(
        () => reading.permutation.add(99),
        throwsUnsupportedError,
        reason: 'the recorded shuffle must not be mutable',
      );
    });

    test('carries the entropy source through untouched', () {
      final local = buildReading(
        spread: jogadaDoDestino,
        permutation: _ordered,
        cutIndex: 0,
        source: EntropySource.localFallback,
        drawnAt: DateTime(2026, 8, 17),
      );
      expect(local.isTrueRandom, isFalse);
      expect(_read(jogadaDoDestino).isTrueRandom, isTrue);
    });

    test('rejects a shuffle too small for the spread', () {
      expect(
        () => buildReading(
          spread: cruzCeltica,
          permutation: const [1, 2, 3],
          cutIndex: 0,
          source: EntropySource.randomOrg,
          drawnAt: DateTime(2026, 8, 17),
        ),
        throwsArgumentError,
      );
    });
  });

  group('Mandala Cigana synthesis', () {
    test('draws four cards and computes the fifth', () {
      expect(mandalaCigana.length, 5);
      expect(mandalaCigana.drawCount, 4);

      final reading = _read(mandalaCigana);
      expect(reading.drawnNumbers.length, 4);
      expect(reading.cards.last.fromSynthesis, isTrue);
      expect(reading.cards.take(4).every((c) => !c.fromSynthesis), isTrue);
    });

    test('the synthesis card is the reduced sum of the drawn four', () {
      final reading = _read(mandalaCigana, cut: 0);
      expect(reading.drawnNumbers, [1, 2, 3, 4]);
      expect(reading.synthesisSum, 10);
      expect(reading.cards.last.cardNumber, 10);
    });

    test('runs the manual example cards end to end', () {
      // The manual prints "17+20+15+24= 66 ... 6+6=12", but that addition is
      // wrong: the sum is 76, which reduces to 7+6 = 13. The engine follows the
      // stated rule rather than the mistyped total.
      final reading = _read(
        mandalaCigana,
        permutation: [17, 20, 15, 24, ..._ordered.where((n) =>
            n != 17 && n != 20 && n != 15 && n != 24)],
      );
      expect(reading.drawnNumbers, [17, 20, 15, 24]);
      expect(reading.synthesisSum, 76);
      expect(reading.cards.last.cardNumber, 13);
    });

    test('the synthesis always lands on a real card, at every cut', () {
      for (var cut = 0; cut < 36; cut++) {
        final reading = _read(mandalaCigana, cut: cut);
        expect(
          reading.cards.last.cardNumber,
          inInclusiveRange(1, kDeckSize),
          reason: 'cut $cut',
        );
      }
    });

    test('spreads without a synthesis slot report no sum', () {
      expect(_read(jogadaDoDestino).synthesisSum, isNull);
      expect(_read(cruzCeltica).synthesisSum, isNull);
    });
  });

  group('spread definitions', () {
    test('ids are unique', () {
      final ids = allSpreads.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('every position carries a label and a meaning', () {
      for (final spread in allSpreads) {
        for (final position in spread.positions) {
          expect(position.label, isNotEmpty, reason: spread.name);
          expect(position.meaning, isNotEmpty, reason: position.label);
        }
      }
    });

    test('no spread needs more cards than the deck holds', () {
      for (final spread in allSpreads) {
        expect(spread.drawCount, lessThanOrEqualTo(kDeckSize));
      }
    });

    test('only the Mandala Cigana computes a slot', () {
      for (final spread in allSpreads) {
        final computed = spread.length - spread.drawCount;
        expect(computed, spread.id == 'mandala' ? 1 : 0, reason: spread.name);
      }
    });

    test('spreadById round-trips, and is null for an unknown id', () {
      for (final spread in allSpreads) {
        expect(spreadById(spread.id), same(spread));
      }
      expect(spreadById('nao-existe'), isNull);
    });
  });
}

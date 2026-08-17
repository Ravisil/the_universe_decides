import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oraculo_cigano/deck/cigano_card.dart';
import 'package:oraculo_cigano/numerology/numerology.dart';

/// Reads the bundled asset straight off disk so the data itself is under test,
/// not just the parser.
CiganoDeck _bundledDeck() =>
    CiganoDeck.parse(File('assets/deck/cigano_deck.json').readAsStringSync());

void main() {
  group('bundled deck asset', () {
    final deck = _bundledDeck();

    test('holds exactly 36 cards', () {
      expect(deck.length, kDeckSize);
    });

    test('is numbered 1..36 with no gaps', () {
      expect(
        deck.all.map((c) => c.number).toList(),
        List<int>.generate(kDeckSize, (i) => i + 1),
      );
    });

    test('every card names itself and its playing-card correspondence', () {
      for (final card in deck.all) {
        expect(card.name, isNotEmpty, reason: 'card ${card.number}');
        expect(card.playingCard, isNotEmpty, reason: card.name);
      }
    });

    test('every card carries a polarity the UI can colour', () {
      for (final card in deck.all) {
        expect(
          card.polarity.toLowerCase(),
          anyOf('positiva', 'negativa'),
          reason: card.name,
        );
      }
    });

    test('every card carries an element', () {
      for (final card in deck.all) {
        expect(card.element, isNotEmpty, reason: card.name);
      }
    });

    test('every card carries readable interpretation text', () {
      for (final card in deck.all) {
        expect(card.description.length, greaterThan(60), reason: card.name);
        expect(card.keywords, isNotEmpty, reason: card.name);
      }
    });

    test('card names are unique', () {
      final names = deck.all.map((c) => c.name).toList();
      expect(names.toSet().length, names.length);
    });

    test('known cards match the source manual', () {
      expect(deck.card(1).name, 'O CAVALEIRO');
      expect(deck.card(1).playingCard, 'Nove de Copas');
      expect(deck.card(28).name, 'O CIGANO');
      expect(deck.card(29).name, 'A CIGANA');
      expect(deck.card(36).name, 'A CRUZ');
      expect(deck.card(36).playingCard, 'Seis de Paus');
    });

    test('the significadoras are cards 28 and 29', () {
      expect(deck.card(28).alternateNames, contains('O Homem'));
      expect(deck.card(29).alternateNames, contains('A Mulher'));
    });
  });

  group('artwork', () {
    final deck = _bundledDeck();

    test('both variants exist on disk for every card', () {
      for (final card in deck.all) {
        expect(
          File(card.modernAsset).existsSync(),
          isTrue,
          reason: 'missing ${card.modernAsset}',
        );
        expect(
          File(card.classicAsset).existsSync(),
          isTrue,
          reason: 'missing ${card.classicAsset}',
        );
      }
    });

    test('asset paths are zero-padded to two digits', () {
      expect(deck.card(1).modernAsset, endsWith('/01.jpg'));
      expect(deck.card(36).classicAsset, endsWith('/36.jpg'));
    });
  });

  group('lookup', () {
    final deck = _bundledDeck();

    test('rejects a number outside the deck', () {
      expect(() => deck.card(0), throwsArgumentError);
      expect(() => deck.card(37), throwsArgumentError);
    });

    test('every reduceToDeck output maps to a real card', () {
      for (var sum = 1; sum <= 36 * 13; sum++) {
        expect(() => deck.card(reduceToDeck(sum)), returnsNormally);
      }
    });
  });

  group('parse', () {
    test('rejects a non-list payload', () {
      expect(() => CiganoDeck.parse('{}'), throwsFormatException);
    });

    test('accepts a minimal card object', () {
      final deck = CiganoDeck.parse('[{"number": 1, "name": "TESTE"}]');
      expect(deck.card(1).name, 'TESTE');
      expect(deck.card(1).alternateNames, isEmpty);
    });
  });
}

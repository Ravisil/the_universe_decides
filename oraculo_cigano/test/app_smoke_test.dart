import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oraculo_cigano/controllers/reading_controller.dart';
import 'package:oraculo_cigano/deck/cigano_card.dart';
import 'package:oraculo_cigano/main.dart';
import 'package:oraculo_cigano/screens/reading_screen.dart';
import 'package:oraculo_cigano/services/random_org_service.dart';
import 'package:oraculo_cigano/spreads/spread.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A shuffle in plain 1..36 order, so assertions can name a concrete card.
final _orderedShuffle = List<int>.generate(36, (i) => i + 1).join('\n');

/// `rootBundle` does not serve assets inside `flutter test`, so the deck is
/// read straight off disk and injected. The JSON under test is still the real
/// bundled asset — only the delivery mechanism differs from production.
final _deck =
    CiganoDeck.parse(File('assets/deck/cigano_deck.json').readAsStringSync());

Widget _app({required String body, bool throwOnCall = false}) => ProviderScope(
  overrides: [
    deckProvider.overrideWith((ref) async => _deck),
    randomOrgServiceProvider.overrideWith((ref) {
      final service = RandomOrgService(
        client: MockClient((_) async {
          if (throwOnCall) throw const _NetworkDown();
          return http.Response(body, 200);
        }),
        random: math.Random(3),
      );
      ref.onDispose(service.dispose);
      return service;
    }),
  ],
  child: const OraculoCiganoApp(),
);

/// A tall surface, so the home list is not truncated by the default 800x600.
void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

/// Pumps a bounded number of frames.
///
/// The shuffling state shows a [CircularProgressIndicator], whose animation
/// never ends, so `pumpAndSettle` cannot be used while it may be on screen.
Future<void> _settle(WidgetTester tester, {int frames = 20}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _openReading(WidgetTester tester, Spread spread) async {
  await tester.tap(find.text(spread.name));
  await _settle(tester);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('boots to the home screen with every spread offered', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(body: _orderedShuffle));
    await _settle(tester);

    expect(find.text('ORÁCULO CIGANO'), findsOne);
    for (final spread in allSpreads) {
      expect(find.text(spread.name), findsOne, reason: spread.name);
    }
  });

  testWidgets('invites the querent to register before any reading', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(body: _orderedShuffle));
    await _settle(tester);

    expect(find.textContaining('Registre seu nome'), findsOne);
  });

  testWidgets('draws the Jogada do Destino and shows the three cards', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(body: _orderedShuffle));
    await _settle(tester);
    await _openReading(tester, jogadaDoDestino);

    expect(find.byType(ReadingScreen), findsOne);
    expect(find.text('PASSADO'), findsOne);
    expect(find.text('PRESENTE'), findsOne);
    expect(find.text('FUTURO'), findsOne);
    // With no querent the cut is 0, so the deal starts at the top of the shuffle.
    expect(find.text('1. O CAVALEIRO'), findsOne);
    expect(find.text('2. OS OBSTÁCULOS'), findsOne);
    expect(find.text('3. O NAVIO'), findsOne);
  });

  testWidgets('a clean RANDOM.ORG answer is reported as true randomness', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(body: _orderedShuffle));
    await _settle(tester);
    await _openReading(tester, jogadaDoDestino);

    expect(find.textContaining('ruído atmosférico real'), findsOne);
    expect(find.textContaining('pseudoaleatório'), findsNothing);
  });

  testWidgets('a failed request is disclosed rather than hidden', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(body: '', throwOnCall: true));
    await _settle(tester);
    await _openReading(tester, jogadaDoDestino);

    // The reading still happens — but it says where the numbers came from.
    expect(find.textContaining('pseudoaleatório'), findsOne);
    expect(find.textContaining('ruído atmosférico real'), findsNothing);
    expect(find.text('PASSADO'), findsOne);
  });

  testWidgets('the Mandala Cigana shows its synthesis arithmetic', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(body: _orderedShuffle));
    await _settle(tester);
    await _openReading(tester, mandalaCigana);

    expect(find.text('SÍNTESE'), findsOne);
    // Cards 1..4 are dealt, so the Síntese is 1+2+3+4 = 10.
    expect(find.textContaining('1 + 2 + 3 + 4 = 10'), findsOne);
    expect(find.text('10. A FOICE'), findsOne);
  });

  testWidgets('a stored querent cuts the deck, changing which cards land', (
    tester,
  ) async {
    _useTallScreen(tester);
    SharedPreferences.setMockInitialValues({
      'querent_v1':
          '{"birthName":"Maria Padilha","fullName":"Maria Padilha",'
              '"birthDate":"1990-07-12T00:00:00.000"}',
    });

    await tester.pumpWidget(_app(body: _orderedShuffle));
    await _settle(tester);

    // The home screen now shows the identity instead of the invitation.
    expect(find.textContaining('Registre seu nome'), findsNothing);
    expect(find.text('Maria Padilha'), findsOne);

    await _openReading(tester, jogadaDoDestino);

    // "MARIA PADILHA" sums to 57 (letters) + 22 (vowels) + 35 (consonants),
    // and 12/07/1990 sums to 29; (57+22+35+29) mod 36 = 35. Cutting the ordered
    // shuffle at 35 therefore deals 36, 1, 2 instead of 1, 2, 3.
    expect(find.text('36. A CRUZ'), findsOne);
    expect(find.text('1. O CAVALEIRO'), findsOne);
    expect(find.text('3. O NAVIO'), findsNothing);
  });

  testWidgets('the reading exposes the full shuffle for auditing', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(body: _orderedShuffle));
    await _settle(tester);
    await _openReading(tester, jogadaDoDestino);

    expect(find.textContaining('Como esta tiragem foi obtida'.toUpperCase()),
        findsOne);
    expect(find.textContaining('EMBARALHAMENTO COMPLETO'), findsOne);
  });

  testWidgets('the deck browser opens on the full deck', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(body: _orderedShuffle));
    await _settle(tester);

    await tester.tap(find.text('Estudar as 36 cartas'));
    await _settle(tester);

    expect(find.text('As 36 cartas'), findsOne);
    // The grid is lazy, so assert on the first card rather than all of them.
    expect(find.text('1. O CAVALEIRO'), findsOne);
  });

  testWidgets('tapping a dealt card opens its full meaning', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(body: _orderedShuffle));
    await _settle(tester);
    await _openReading(tester, jogadaDoDestino);

    await tester.tap(find.text('1. O CAVALEIRO'));
    await _settle(tester);

    expect(find.text('1. O CAVALEIRO'), findsOne);
    expect(find.textContaining('NESTA POSIÇÃO'), findsOne);
    expect(find.text('Nove de Copas'), findsOne);
  });

  testWidgets('the about screen states the fallback rule', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(body: _orderedShuffle));
    await _settle(tester);

    await tester.tap(find.text('Como o app decide'));
    await _settle(tester);

    expect(find.textContaining('nunca é'), findsOne);
    expect(find.textContaining('ruído atmosférico'), findsWidgets);
  });
}

/// Stands in for a network error without importing dart:io socket types.
class _NetworkDown implements Exception {
  const _NetworkDown();
}

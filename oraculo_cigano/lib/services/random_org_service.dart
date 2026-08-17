import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

const _integersUrl = 'https://www.random.org/integers/';
const _sequencesUrl = 'https://www.random.org/sequences/';

/// Keep the wait short so a reading never hangs on a slow network.
const _timeout = Duration(seconds: 8);

final randomOrgServiceProvider = Provider<RandomOrgService>((ref) {
  final service = RandomOrgService();
  ref.onDispose(service.dispose);
  return service;
});

/// Where the numbers behind a reading actually came from.
///
/// The distinction is not cosmetic. The whole premise of the app is that the
/// shuffle is driven by atmospheric noise, so a reading produced by the local
/// pseudo-random fallback must never be presented as a RANDOM.ORG draw.
enum EntropySource {
  /// True randomness from RANDOM.ORG (atmospheric noise).
  randomOrg,

  /// Local pseudo-randomness, used only when RANDOM.ORG cannot answer.
  localFallback,
}

/// A draw plus the honest provenance of the numbers in it.
class EntropyResult {
  const EntropyResult({required this.values, required this.source});

  final List<int> values;
  final EntropySource source;

  bool get isTrueRandom => source == EntropySource.randomOrg;
}

/// Emitted whenever a request fell back to local randomness, so the UI can warn.
class RandomOrgFallbackEvent {
  const RandomOrgFallbackEvent();
}

/// Central entropy source for the whole app.
///
/// Two operations, deliberately kept separate:
///
/// * [fetchIntegers] draws independent integers — they may repeat.
/// * [fetchSequence] draws a *permutation* — every value appears exactly once.
///
/// A card spread needs the second one. Drawing five cards with five independent
/// integers can hand you the same card twice, which is impossible with a
/// physical deck, so every spread in this app is cut from one shuffled
/// permutation instead of from N independent draws. That also means one HTTP
/// request per reading rather than N, which matters because RANDOM.ORG limits
/// quota per IP.
class RandomOrgService {
  RandomOrgService({http.Client? client, math.Random? random})
    : _client = client ?? http.Client(),
      _random = random ?? math.Random.secure();

  final http.Client _client;
  final math.Random _random;
  final StreamController<RandomOrgFallbackEvent> _fallbackController =
      StreamController<RandomOrgFallbackEvent>.broadcast();

  Stream<RandomOrgFallbackEvent> get fallbackEvents =>
      _fallbackController.stream;

  /// [count] independent integers in `[min, max]`. Values may repeat.
  Future<EntropyResult> fetchIntegers({
    required int count,
    required int min,
    required int max,
  }) async {
    if (count <= 0 || max < min) {
      return const EntropyResult(values: [], source: EntropySource.randomOrg);
    }

    // Built before the request so every failure path below has an answer ready
    // and a reading is never blocked on the network.
    final fallback = List<int>.generate(
      count,
      (_) => min + _random.nextInt(max - min + 1),
    );

    final uri = Uri.parse(_integersUrl).replace(
      queryParameters: {
        'num': '$count',
        'min': '$min',
        'max': '$max',
        'col': '1',
        'base': '10',
        'format': 'plain',
        'rnd': 'new',
      },
    );

    final values = await _plainIntegers(uri);
    if (values == null || values.length != count) {
      return _fellBack(fallback);
    }
    if (values.any((value) => value < min || value > max)) {
      return _fellBack(fallback);
    }
    return EntropyResult(values: values, source: EntropySource.randomOrg);
  }

  /// A shuffled permutation of every integer in `[min, max]`, no repeats.
  ///
  /// This is the shuffle that a reading is cut from.
  Future<EntropyResult> fetchSequence({required int min, required int max}) async {
    if (max < min) {
      return const EntropyResult(values: [], source: EntropySource.randomOrg);
    }

    final fallback = List<int>.generate(max - min + 1, (i) => min + i);
    _shuffleInPlace(fallback);

    final uri = Uri.parse(_sequencesUrl).replace(
      queryParameters: {
        'min': '$min',
        'max': '$max',
        'col': '1',
        'format': 'plain',
        'rnd': 'new',
      },
    );

    final values = await _plainIntegers(uri);
    if (values == null || !_isPermutation(values, min, max)) {
      return _fellBack(fallback);
    }
    return EntropyResult(values: values, source: EntropySource.randomOrg);
  }

  /// Fetches and parses the shared `format=plain` payload: one integer per line.
  ///
  /// Returns null for anything that is not a clean 200 with parseable numbers,
  /// so both callers treat a malformed payload exactly like being offline.
  Future<List<int>?> _plainIntegers(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        return null;
      }
      final parsed = response.body
          .trim()
          .split(RegExp(r'\s+'))
          .where((token) => token.isNotEmpty)
          .map(int.tryParse)
          .toList();
      if (parsed.isEmpty || parsed.contains(null)) {
        return null;
      }
      return parsed.cast<int>();
    } on TimeoutException {
      return null;
    } catch (_) {
      return null;
    }
  }

  static bool _isPermutation(List<int> values, int min, int max) {
    final expected = max - min + 1;
    if (values.length != expected) {
      return false;
    }
    final seen = <int>{};
    for (final value in values) {
      if (value < min || value > max || !seen.add(value)) {
        return false;
      }
    }
    return true;
  }

  void _shuffleInPlace(List<int> values) {
    for (var i = values.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final tmp = values[i];
      values[i] = values[j];
      values[j] = tmp;
    }
  }

  EntropyResult _fellBack(List<int> fallback) {
    if (!_fallbackController.isClosed) {
      _fallbackController.add(const RandomOrgFallbackEvent());
    }
    return EntropyResult(
      values: fallback,
      source: EntropySource.localFallback,
    );
  }

  void dispose() {
    _fallbackController.close();
    _client.close();
  }
}

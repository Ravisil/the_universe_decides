import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oraculo_cigano/numerology/numerology.dart';
import 'package:oraculo_cigano/services/random_org_service.dart';

RandomOrgService _service(
  Future<http.Response> Function(http.Request request) handler,
) => RandomOrgService(client: MockClient(handler), random: math.Random(7));

void main() {
  group('fetchSequence', () {
    test('parses a plain permutation and reports RANDOM.ORG as the source', () async {
      final body = List<int>.generate(36, (i) => 36 - i).join('\n');
      final service = _service((_) async => http.Response(body, 200));

      final result = await service.fetchSequence(min: 1, max: 36);

      expect(result.source, EntropySource.randomOrg);
      expect(result.isTrueRandom, isTrue);
      expect(result.values.length, 36);
      expect(result.values.toSet().length, 36);
      expect(result.values.first, 36);
      service.dispose();
    });

    test('requests the sequences endpoint, not integers', () async {
      Uri? seen;
      final service = _service((request) async {
        seen = request.url;
        return http.Response(List<int>.generate(36, (i) => i + 1).join('\n'), 200);
      });

      await service.fetchSequence(min: 1, max: 36);

      expect(seen!.path, contains('sequences'));
      expect(seen!.queryParameters['min'], '1');
      expect(seen!.queryParameters['max'], '36');
      expect(seen!.queryParameters['format'], 'plain');
      service.dispose();
    });

    test('falls back when the payload repeats a value', () async {
      // 36 numbers, but 1 appears twice and 36 never does.
      final broken = [1, ...List<int>.generate(35, (i) => i + 1)].join('\n');
      final service = _service((_) async => http.Response(broken, 200));

      final result = await service.fetchSequence(min: 1, max: 36);

      expect(result.source, EntropySource.localFallback);
      expect(result.values.toSet().length, 36, reason: 'fallback is a real permutation');
      service.dispose();
    });

    test('falls back when the payload is short', () async {
      final service = _service(
        (_) async => http.Response('1\n2\n3', 200),
      );

      final result = await service.fetchSequence(min: 1, max: 36);

      expect(result.source, EntropySource.localFallback);
      expect(result.values.length, 36);
      service.dispose();
    });

    test('falls back on a non-200', () async {
      final service = _service((_) async => http.Response('nope', 503));

      final result = await service.fetchSequence(min: 1, max: 36);

      expect(result.source, EntropySource.localFallback);
      service.dispose();
    });

    test('falls back when the request throws', () async {
      final service = _service((_) async => throw const _Boom());

      final result = await service.fetchSequence(min: 1, max: 36);

      expect(result.source, EntropySource.localFallback);
      expect(result.values.toSet().length, 36);
      service.dispose();
    });

    test('falls back on unparseable text', () async {
      final service = _service(
        (_) async => http.Response('Error: quota exceeded', 200),
      );

      final result = await service.fetchSequence(min: 1, max: 36);

      expect(result.source, EntropySource.localFallback);
      service.dispose();
    });

    test('announces every fallback exactly once', () async {
      final service = _service((_) async => http.Response('', 500));
      final events = <RandomOrgFallbackEvent>[];
      final subscription = service.fallbackEvents.listen(events.add);

      await service.fetchSequence(min: 1, max: 36);
      await service.fetchSequence(min: 1, max: 36);
      await Future<void>.delayed(Duration.zero);

      expect(events.length, 2);
      await subscription.cancel();
      service.dispose();
    });

    test('emits nothing when RANDOM.ORG answers cleanly', () async {
      final body = List<int>.generate(36, (i) => i + 1).join('\n');
      final service = _service((_) async => http.Response(body, 200));
      final events = <RandomOrgFallbackEvent>[];
      final subscription = service.fallbackEvents.listen(events.add);

      await service.fetchSequence(min: 1, max: 36);
      await Future<void>.delayed(Duration.zero);

      expect(events, isEmpty);
      await subscription.cancel();
      service.dispose();
    });

    test('the local fallback shuffles rather than returning sorted order', () async {
      final service = RandomOrgService(
        client: MockClient((_) async => http.Response('', 500)),
        random: math.Random(1),
      );

      final result = await service.fetchSequence(min: 1, max: kDeckSize);

      expect(result.values, isNot(List<int>.generate(36, (i) => i + 1)));
      expect(result.values.toSet().length, 36);
      service.dispose();
    });
  });

  group('fetchIntegers', () {
    test('returns the parsed values', () async {
      final service = _service((_) async => http.Response('4\n9\n2', 200));

      final result = await service.fetchIntegers(count: 3, min: 1, max: 36);

      expect(result.values, [4, 9, 2]);
      expect(result.source, EntropySource.randomOrg);
      service.dispose();
    });

    test('falls back when a value sits outside the range', () async {
      final service = _service((_) async => http.Response('4\n99\n2', 200));

      final result = await service.fetchIntegers(count: 3, min: 1, max: 36);

      expect(result.source, EntropySource.localFallback);
      expect(result.values.every((v) => v >= 1 && v <= 36), isTrue);
      service.dispose();
    });

    test('returns empty for a nonsensical request without calling out', () async {
      var called = false;
      final service = _service((_) async {
        called = true;
        return http.Response('1', 200);
      });

      final result = await service.fetchIntegers(count: 0, min: 1, max: 36);

      expect(result.values, isEmpty);
      expect(called, isFalse);
      service.dispose();
    });
  });
}

class _Boom implements Exception {
  const _Boom();
}

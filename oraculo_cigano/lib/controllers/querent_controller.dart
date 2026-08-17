import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../numerology/numerology.dart';

final querentProvider = NotifierProvider<QuerentNotifier, Querent?>(
  QuerentNotifier.new,
);

/// The querent's identity, persisted on the device only.
///
/// No account, no backend: the names and the birth date never leave the phone.
class QuerentNotifier extends Notifier<Querent?> {
  static const _key = 'querent_v1';

  @override
  Querent? build() {
    unawaited(_load());
    return null;
  }

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_key);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final birthName = decoded['birthName'];
      final fullName = decoded['fullName'];
      final birthDate = DateTime.tryParse(decoded['birthDate']?.toString() ?? '');
      if (birthName is! String || fullName is! String || birthDate == null) {
        return;
      }
      state = Querent(
        birthName: birthName,
        fullName: fullName,
        birthDate: birthDate,
      );
    } catch (_) {
      // Corrupted storage must never block a reading; start blank instead.
    }
  }

  Future<void> save(Querent querent) async {
    state = querent;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _key,
        jsonEncode({
          'birthName': querent.birthName,
          'fullName': querent.fullName,
          'birthDate': querent.birthDate.toIso8601String(),
        }),
      );
    } catch (_) {
      // Losing the persisted copy is survivable — the in-memory one still works.
    }
  }

  Future<void> clear() async {
    state = null;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_key);
    } catch (_) {
      // Nothing useful to do; the in-memory state is already cleared.
    }
  }
}

/// The numerology derived from the stored querent, or an empty profile.
final numerologyProfileProvider = Provider<NumerologyProfile>((ref) {
  final querent = ref.watch(querentProvider);
  if (querent == null) return NumerologyProfile.empty;
  return profileFor(querent);
});

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../deck/cigano_card.dart';
import '../numerology/numerology.dart';
import '../reading/reading_engine.dart';
import '../services/random_org_service.dart';
import '../spreads/spread.dart';
import 'querent_controller.dart';

/// The bundled deck, loaded once.
final deckProvider = FutureProvider<CiganoDeck>((ref) => CiganoDeck.load());

class ReadingState {
  const ReadingState({this.reading, this.isDrawing = false, this.error});

  final Reading? reading;
  final bool isDrawing;
  final String? error;

  static const _unset = Object();

  ReadingState copyWith({
    Object? reading = _unset,
    bool? isDrawing,
    Object? error = _unset,
  }) => ReadingState(
    reading: reading == _unset ? this.reading : reading as Reading?,
    isDrawing: isDrawing ?? this.isDrawing,
    error: error == _unset ? this.error : error as String?,
  );
}

final readingControllerProvider =
    NotifierProvider<ReadingController, ReadingState>(ReadingController.new);

/// Drives a draw: one shuffle from RANDOM.ORG, cut at the querent's index.
class ReadingController extends Notifier<ReadingState> {
  late final RandomOrgService _randomOrg;

  @override
  ReadingState build() {
    _randomOrg = ref.read(randomOrgServiceProvider);
    return const ReadingState();
  }

  /// Draws [spread].
  ///
  /// The cut comes from the querent's numerology when one is stored. With no
  /// querent the cut is 0, which is honest: there is nobody to cut the deck, so
  /// the reading is the raw shuffle.
  Future<void> draw(Spread spread) async {
    if (state.isDrawing) return;
    state = state.copyWith(isDrawing: true, error: null);

    final entropy = await _randomOrg.fetchSequence(min: 1, max: kDeckSize);
    if (entropy.values.length < spread.drawCount) {
      state = state.copyWith(
        isDrawing: false,
        error: 'Não foi possível embaralhar as 36 cartas.',
      );
      return;
    }

    final profile = ref.read(numerologyProfileProvider);
    state = ReadingState(
      isDrawing: false,
      reading: buildReading(
        spread: spread,
        permutation: entropy.values,
        cutIndex: profile.isEmpty ? 0 : profile.cutIndex,
        source: entropy.source,
        drawnAt: DateTime.now(),
      ),
    );
  }

  void clear() {
    state = const ReadingState();
  }
}

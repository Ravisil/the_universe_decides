import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/reading_controller.dart';
import '../layout/ritual_breakpoint.dart';
import '../theme/app_colors.dart';
import '../widgets/ritual_widgets.dart';
import 'card_detail_screen.dart';

/// The whole deck, for study rather than for a reading.
class DeckScreen extends ConsumerWidget {
  const DeckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deck = ref.watch(deckProvider);
    final band = ritualBandOf(context);
    final columns = switch (band) {
      RitualBand.compact => 3,
      RitualBand.medium => 5,
      RitualBand.expanded => 7,
    };

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        title: const Text('As 36 cartas'),
      ),
      body: RitualBackground(
        child: SafeArea(
          child: switch (deck) {
            AsyncData(:final value) => GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                childAspectRatio: 0.5,
                crossAxisSpacing: 6,
                mainAxisSpacing: 12,
              ),
              itemCount: value.length,
              itemBuilder: (context, index) {
                final card = value.all[index];
                return SpreadSlot(
                  label: card.playingCard,
                  card: card,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CardDetailScreen(card: card),
                    ),
                  ),
                );
              },
            ),
            AsyncError(:final error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Não foi possível carregar o baralho: $error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
              ),
            ),
            _ => const Center(
              child: CircularProgressIndicator(color: AppColors.gold),
            ),
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/querent_controller.dart';
import '../controllers/reading_controller.dart';
import '../spreads/spread.dart';
import '../theme/app_colors.dart';
import '../widgets/ritual_widgets.dart';
import 'about_screen.dart';
import 'card_detail_screen.dart';
import 'deck_screen.dart';
import 'querent_screen.dart';
import 'reading_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final querent = ref.watch(querentProvider);
    final profile = ref.watch(numerologyProfileProvider);
    final deck = ref.watch(deckProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: RitualBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              const Text(
                'ORÁCULO CIGANO',
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'As 36 cartas, embaralhadas\npor ruído atmosférico.',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 25,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 22),

              // Querent card: either an invitation or the stored identity.
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const QuerentScreen()),
                ),
                child: RitualPanel(
                  title: 'Consulente',
                  accent: querent == null ? AppColors.rose : AppColors.gold,
                  child: querent == null
                      ? const Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Registre seu nome e data de nascimento para '
                                'que o baralho seja cortado por você.',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13.5,
                                  height: 1.45,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: AppColors.textMuted,
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    querent.fullName,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Corte ${profile.cutIndex}  ·  '
                                    'Carta de nascimento '
                                    '${profile.birthCard}',
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            switch (deck) {
                              AsyncData(:final value) when !profile.isEmpty =>
                                GestureDetector(
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => CardDetailScreen(
                                        card: value.card(profile.birthCard),
                                      ),
                                    ),
                                  ),
                                  child: CardFace(
                                    card: value.card(profile.birthCard),
                                    width: 52,
                                  ),
                                ),
                              _ => const SizedBox.shrink(),
                            },
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                'ESCOLHA A TIRAGEM',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),

              for (final spread in allSpreads) ...[
                _SpreadTile(spread: spread),
                const SizedBox(height: 10),
              ],

              const SizedBox(height: 14),
              RitualButton(
                label: 'Estudar as 36 cartas',
                icon: Icons.grid_view_rounded,
                isPrimary: false,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const DeckScreen()),
                ),
              ),
              const SizedBox(height: 10),
              RitualButton(
                label: 'Como o app decide',
                icon: Icons.info_outline,
                isPrimary: false,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpreadTile extends StatelessWidget {
  const _SpreadTile({required this.spread});

  final Spread spread;

  @override
  Widget build(BuildContext context) {
    final drawn = spread.drawCount;
    final computed = spread.length - drawn;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ReadingScreen(spread: spread),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0x22A79BC4)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${spread.length}',
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spread.name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    computed > 0
                        ? '${spread.subtitle} · $drawn sorteadas + '
                              '$computed calculada'
                        : spread.subtitle,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

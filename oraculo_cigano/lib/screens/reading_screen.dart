import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/querent_controller.dart';
import '../controllers/reading_controller.dart';
import '../deck/cigano_card.dart';
import '../layout/ritual_breakpoint.dart';
import '../reading/reading_engine.dart';
import '../spreads/spread.dart';
import '../theme/app_colors.dart';
import '../widgets/ritual_widgets.dart';
import 'card_detail_screen.dart';

/// Draws a spread and shows it, together with the full derivation.
class ReadingScreen extends ConsumerStatefulWidget {
  const ReadingScreen({super.key, required this.spread});

  final Spread spread;

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  bool _useClassicArt = false;

  @override
  void initState() {
    super.initState();
    // Draw as soon as the screen opens: the user already chose the spread.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(readingControllerProvider.notifier).draw(widget.spread);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(readingControllerProvider);
    final deck = ref.watch(deckProvider);
    final band = ritualBandOf(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        title: Text(widget.spread.name),
        actions: [
          IconButton(
            tooltip: _useClassicArt ? 'Arte ilustrada' : 'Arte tradicional',
            icon: Icon(
              _useClassicArt ? Icons.auto_awesome : Icons.style_outlined,
            ),
            onPressed: () => setState(() => _useClassicArt = !_useClassicArt),
          ),
        ],
      ),
      body: RitualBackground(
        child: SafeArea(
          child: switch ((state, deck)) {
            (ReadingState(isDrawing: true), _) => const _Shuffling(),
            (ReadingState(error: final String error), _) => _Failure(
              message: error,
              onRetry: () => ref
                  .read(readingControllerProvider.notifier)
                  .draw(widget.spread),
            ),
            (ReadingState(reading: final Reading reading), AsyncData(:final value)) =>
              _Result(
                reading: reading,
                deck: value,
                band: band,
                useClassicArt: _useClassicArt,
                onRedraw: () => ref
                    .read(readingControllerProvider.notifier)
                    .draw(widget.spread),
              ),
            (_, AsyncError(:final error)) => _Failure(
              message: 'Não foi possível carregar o baralho: $error',
              onRetry: null,
            ),
            _ => const _Shuffling(),
          },
        ),
      ),
    );
  }
}

class _Shuffling extends StatelessWidget {
  const _Shuffling();

  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(color: AppColors.gold),
        SizedBox(height: 20),
        Text(
          'Embaralhando as 36 cartas\ncom ruído atmosférico…',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, height: 1.5),
        ),
      ],
    ),
  );
}

class _Failure extends StatelessWidget {
  const _Failure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: AppColors.rose, size: 40),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textPrimary, height: 1.45),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 24),
            RitualButton(label: 'Tentar de novo', onPressed: onRetry),
          ],
        ],
      ),
    ),
  );
}

class _Result extends ConsumerWidget {
  const _Result({
    required this.reading,
    required this.deck,
    required this.band,
    required this.useClassicArt,
    required this.onRedraw,
  });

  final Reading reading;
  final CiganoDeck deck;
  final RitualBand band;
  final bool useClassicArt;
  final VoidCallback onRedraw;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(numerologyProfileProvider);
    final columns = columnsForBand(band, reading.spread.columns);

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ProvenanceBanner(source: reading.source),
        ),
        const SizedBox(height: 16),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            childAspectRatio: 0.46,
            crossAxisSpacing: 4,
            mainAxisSpacing: 10,
          ),
          itemCount: reading.cards.length,
          itemBuilder: (context, index) {
            final drawn = reading.cards[index];
            final card = deck.card(drawn.cardNumber);
            return SpreadSlot(
              label: drawn.position.label,
              card: card,
              useClassicArt: useClassicArt,
              isSynthesis: drawn.fromSynthesis,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CardDetailScreen(
                    card: card,
                    positionLabel: drawn.position.label,
                    positionMeaning: drawn.position.meaning,
                    synthesisNote: drawn.fromSynthesis
                        ? _synthesisNote(reading)
                        : null,
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 18),
        RitualPanel(
          title: 'Como esta tiragem foi obtida',
          child: Column(
            children: [
              DataRow2(
                label: 'Fonte do embaralhamento',
                detail: reading.isTrueRandom
                    ? 'RANDOM.ORG · /sequences/ · permutação de 1 a 36'
                    : 'Fallback local · Fisher-Yates sobre Random.secure()',
                value: reading.isTrueRandom ? 'RANDOM.ORG' : 'LOCAL',
              ),
              DataRow2(
                label: 'Corte do consulente',
                detail: profile.isEmpty
                    ? 'Sem consulente registrado: o baralho não foi cortado.'
                    : 'Soma dos números do consulente, módulo 36.',
                value: '${reading.cutIndex}',
                emphasise: true,
              ),
              if (reading.synthesisSum != null)
                DataRow2(
                  label: 'Síntese',
                  detail:
                      '${reading.drawnNumbers.join(' + ')} = '
                      '${reading.synthesisSum}'
                      '${reading.synthesisSum! > 36 ? ', reduzido' : ''}',
                  value: '${reading.cards.last.cardNumber}',
                  emphasise: true,
                ),
            ],
          ),
        ),

        const SizedBox(height: 14),
        RitualPanel(
          title: 'Embaralhamento completo',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'A ordem em que as 36 cartas saíram. A tiragem começa na '
                'posição do corte.',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 5,
                runSpacing: 5,
                children: [
                  for (var i = 0; i < reading.permutation.length; i++)
                    _PermutationChip(
                      value: reading.permutation[i],
                      isCut: i == reading.cutIndex,
                    ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        RitualButton(
          label: 'Nova tiragem',
          icon: Icons.refresh,
          onPressed: onRedraw,
        ),
      ],
    );
  }

  static String _synthesisNote(Reading reading) =>
      'Esta carta não foi sorteada. Ela vem da soma '
      '${reading.drawnNumbers.join(' + ')} = ${reading.synthesisSum}'
      '${reading.synthesisSum! > 36 ? ', reduzida pela regra do manual' : ''}.';
}

class _PermutationChip extends StatelessWidget {
  const _PermutationChip({required this.value, required this.isCut});

  final int value;
  final bool isCut;

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    padding: const EdgeInsets.symmetric(vertical: 5),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: isCut
          ? AppColors.gold.withValues(alpha: 0.22)
          : AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(7),
      border: Border.all(
        color: isCut ? AppColors.gold : Colors.transparent,
      ),
    ),
    child: Text(
      '$value',
      style: TextStyle(
        color: isCut ? AppColors.gold : AppColors.textMuted,
        fontSize: 11.5,
        fontWeight: isCut ? FontWeight.w800 : FontWeight.w500,
      ),
    ),
  );
}

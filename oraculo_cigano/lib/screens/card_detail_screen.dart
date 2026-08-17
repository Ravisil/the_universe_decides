import 'package:flutter/material.dart';

import '../deck/cigano_card.dart';
import '../theme/app_colors.dart';
import '../widgets/ritual_widgets.dart';

/// Everything the manual says about one lâmina.
class CardDetailScreen extends StatelessWidget {
  const CardDetailScreen({
    super.key,
    required this.card,
    this.positionLabel,
    this.positionMeaning,
    this.synthesisNote,
  });

  final CiganoCard card;

  /// Set when the card is being read inside a spread slot.
  final String? positionLabel;
  final String? positionMeaning;

  /// Set when this slot was computed rather than drawn.
  final String? synthesisNote;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        title: Text('${card.number}. ${card.name}'),
      ),
      body: RitualBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: CardFace(card: card)),
                  const SizedBox(width: 12),
                  Expanded(child: CardFace(card: card, useClassicArt: true)),
                ],
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'arte ilustrada  ·  arte tradicional',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ),
              const SizedBox(height: 18),

              if (positionLabel != null) ...[
                RitualPanel(
                  title: 'Nesta posição — $positionLabel',
                  accent: AppColors.gold,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        positionMeaning ?? '',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13.5,
                          height: 1.45,
                        ),
                      ),
                      if (synthesisNote != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          synthesisNote!,
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              RitualPanel(
                title: 'Identidade',
                child: Column(
                  children: [
                    DataRow2(label: 'Número', value: '${card.number}'),
                    if (card.alternateNames.isNotEmpty)
                      DataRow2(
                        label: 'Também chamada',
                        value: card.alternateNames.join(' · '),
                      ),
                    DataRow2(
                      label: 'Baralho comum',
                      value: card.playingCard,
                    ),
                    if (card.orixa.isNotEmpty)
                      DataRow2(label: 'Orixá / linha', value: card.orixa),
                    DataRow2(label: 'Elemento', value: card.element),
                    _polarityRow(card),
                    if (card.petitLenormand.isNotEmpty)
                      DataRow2(
                        label: 'Petit Lenormand',
                        value: card.petitLenormand,
                      ),
                  ],
                ),
              ),

              if (card.keywords.isNotEmpty) ...[
                const SizedBox(height: 14),
                RitualPanel(
                  title: 'Palavras-chave',
                  accent: AppColors.gold,
                  child: Text(
                    card.keywords,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],

              if (card.summary.isNotEmpty) ...[
                const SizedBox(height: 14),
                RitualPanel(
                  title: 'Leitura direta',
                  child: Text(
                    card.summary,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
              ],

              if (card.description.isNotEmpty) ...[
                const SizedBox(height: 14),
                RitualPanel(
                  title: 'Interpretação',
                  child: Text(
                    card.description,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.55,
                    ),
                  ),
                ),
              ],

              if (card.symbolism.isNotEmpty) ...[
                const SizedBox(height: 14),
                RitualPanel(
                  title: 'Simbologia',
                  child: Text(
                    card.symbolism,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.55,
                    ),
                  ),
                ),
              ],

              if (card.message.isNotEmpty) ...[
                const SizedBox(height: 14),
                RitualPanel(
                  title: 'Mensagem',
                  accent: AppColors.sage,
                  child: Text(
                    card.message,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _polarityRow(CiganoCard card) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        const Expanded(
          child: Text(
            'Polaridade',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 13.5),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: (card.isPositive ? AppColors.sage : AppColors.rose)
                .withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: (card.isPositive ? AppColors.sage : AppColors.rose)
                  .withValues(alpha: 0.6),
            ),
          ),
          child: Text(
            card.polarity,
            style: TextStyle(
              color: card.isPositive ? AppColors.sage : AppColors.rose,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/querent_controller.dart';
import '../controllers/reading_controller.dart';
import '../deck/cigano_card.dart';
import '../numerology/numerology.dart';
import '../theme/app_colors.dart';
import '../widgets/ritual_widgets.dart';
import 'card_detail_screen.dart';

/// Collects the querent's names and birth date, and shows the numbers they
/// produce — including the arithmetic, so nothing has to be taken on faith.
class QuerentScreen extends ConsumerStatefulWidget {
  const QuerentScreen({super.key});

  @override
  ConsumerState<QuerentScreen> createState() => _QuerentScreenState();
}

class _QuerentScreenState extends ConsumerState<QuerentScreen> {
  final _birthNameController = TextEditingController();
  final _fullNameController = TextEditingController();
  DateTime? _birthDate;
  bool _loadedOnce = false;

  @override
  void dispose() {
    _birthNameController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  void _adoptStored(Querent? querent) {
    if (_loadedOnce || querent == null) return;
    _loadedOnce = true;
    _birthNameController.text = querent.birthName;
    _fullNameController.text = querent.fullName;
    _birthDate = querent.birthDate;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 30, 1, 1),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Data de nascimento',
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  Future<void> _save() async {
    final birthDate = _birthDate;
    if (birthDate == null) return;
    final querent = Querent(
      birthName: _birthNameController.text.trim(),
      fullName: _fullNameController.text.trim(),
      birthDate: birthDate,
    );
    if (!querent.isComplete) return;
    await ref.read(querentProvider.notifier).save(querent);
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final stored = ref.watch(querentProvider);
    _adoptStored(stored);
    final profile = ref.watch(numerologyProfileProvider);
    final deck = ref.watch(deckProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        title: const Text('O consulente'),
      ),
      body: RitualBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              RitualPanel(
                title: 'Quem consulta',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Estes dados ficam apenas neste aparelho e servem para '
                      'calcular o corte do baralho e a sua carta de '
                      'nascimento.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _field(
                      controller: _birthNameController,
                      label: 'Nome de nascimento',
                      hint: 'Como consta no registro',
                    ),
                    const SizedBox(height: 12),
                    _field(
                      controller: _fullNameController,
                      label: 'Nome completo em uso',
                      hint: 'O nome pelo qual você é chamado hoje',
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0x33A79BC4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _birthDate == null
                                  ? 'Data de nascimento'
                                  : _formatDate(_birthDate!),
                              style: TextStyle(
                                color: _birthDate == null
                                    ? AppColors.textMuted
                                    : AppColors.textPrimary,
                                fontSize: 14.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    RitualButton(
                      label: 'Guardar',
                      icon: Icons.check,
                      onPressed: _canSave ? _save : null,
                    ),
                  ],
                ),
              ),

              if (!profile.isEmpty) ...[
                const SizedBox(height: 16),
                RitualPanel(
                  title: 'Seus números',
                  accent: AppColors.gold,
                  child: Column(
                    children: [
                      DataRow2(
                        label: 'Caminho de Vida',
                        detail:
                            'Dígitos da data de nascimento: '
                            '${profile.lifePathRaw}',
                        value: '${profile.lifePath}',
                      ),
                      DataRow2(
                        label: 'Expressão',
                        detail:
                            'Todas as letras do nome de nascimento: '
                            '${profile.expressionRaw}',
                        value: '${profile.expression}',
                      ),
                      DataRow2(
                        label: 'Motivação',
                        detail: 'Vogais do nome de nascimento: '
                            '${profile.soulRaw}',
                        value: '${profile.soul}',
                      ),
                      DataRow2(
                        label: 'Impressão',
                        detail:
                            'Consoantes do nome em uso: '
                            '${profile.personalityRaw}',
                        value: '${profile.personality}',
                      ),
                      const Divider(color: Color(0x22A79BC4), height: 24),
                      DataRow2(
                        label: 'Corte do baralho',
                        detail:
                            '(${profile.expressionRaw} + ${profile.soulRaw} + '
                            '${profile.personalityRaw} + '
                            '${profile.lifePathRaw}) mod 36',
                        value: '${profile.cutIndex}',
                        emphasise: true,
                      ),
                      DataRow2(
                        label: 'Carta de Nascimento',
                        detail:
                            '${profile.expressionRaw} + ${profile.lifePathRaw}'
                            ', reduzido a 1–36',
                        value: '${profile.birthCard}',
                        emphasise: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                switch (deck) {
                  AsyncData(:final value) => _BirthCardTile(
                    card: value.card(profile.birthCard),
                  ),
                  _ => const SizedBox.shrink(),
                },

                const SizedBox(height: 16),
                RitualPanel(
                  title: 'Uma nota honesta',
                  child: const Text(
                    'O corte não altera o sorteio: girar uma permutação '
                    'aleatória por um número fixo continua dando uma '
                    'permutação aleatória — exatamente como cortar um baralho '
                    'já embaralhado. O que ele faz é garantir que duas pessoas '
                    'diferentes recebam cartas diferentes do mesmo '
                    'embaralhamento.',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                RitualButton(
                  label: 'Apagar meus dados',
                  icon: Icons.delete_outline,
                  isPrimary: false,
                  onPressed: () async {
                    await ref.read(querentProvider.notifier).clear();
                    if (!context.mounted) return;
                    _birthNameController.clear();
                    _fullNameController.clear();
                    setState(() => _birthDate = null);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool get _canSave =>
      _birthDate != null &&
      nameLetters(_birthNameController.text).isNotEmpty &&
      nameLetters(_fullNameController.text).isNotEmpty;

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) => TextField(
    controller: controller,
    onChanged: (_) => setState(() {}),
    textCapitalization: TextCapitalization.words,
    style: const TextStyle(color: AppColors.textPrimary),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: AppColors.textMuted),
      hintStyle: const TextStyle(color: Color(0x66A79BC4), fontSize: 13),
      filled: true,
      fillColor: AppColors.surfaceRaised,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0x33A79BC4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.gold, width: 1.4),
      ),
    ),
  );

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class _BirthCardTile extends StatelessWidget {
  const _BirthCardTile({required this.card});

  final CiganoCard card;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CardDetailScreen(card: card)),
    ),
    borderRadius: BorderRadius.circular(20),
    child: RitualPanel(
      title: 'Sua carta de nascimento',
      accent: AppColors.gold,
      child: Row(
        children: [
          SizedBox(width: 84, child: CardFace(card: card, width: 84)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${card.number}. ${card.name}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  card.keywords,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Não depende de sorteio: é fixa desde o seu nascimento.',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

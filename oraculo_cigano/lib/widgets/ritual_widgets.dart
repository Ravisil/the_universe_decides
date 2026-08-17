import 'package:flutter/material.dart';

import '../deck/cigano_card.dart';
import '../services/random_org_service.dart';
import '../theme/app_colors.dart';

/// The candle-lit gradient behind every screen.
class RitualBackground extends StatelessWidget {
  const RitualBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.7),
          radius: 1.4,
          colors: [Color(0xFF241A3F), AppColors.scaffoldBackground],
        ),
      ),
      child: child,
    );
  }
}

class RitualButton extends StatelessWidget {
  const RitualButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isPrimary = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 10)],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );

    if (!isPrimary) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: Color(0x55A79BC4)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: child,
      );
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: const Color(0xFF241503),
        disabledBackgroundColor: const Color(0xFF3A3055),
        disabledForegroundColor: AppColors.textMuted,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 17),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: child,
    );
  }
}

/// A titled panel — the app's one container shape.
class RitualPanel extends StatelessWidget {
  const RitualPanel({
    super.key,
    this.title,
    required this.child,
    this.accent,
  });

  final String? title;
  final Widget child;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: (accent ?? AppColors.textMuted).withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!.toUpperCase(),
              style: TextStyle(
                color: accent ?? AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

/// States plainly where a reading's numbers came from.
///
/// This is the app's central honesty affordance: a reading produced by the
/// local fallback is never allowed to look like a RANDOM.ORG reading.
class ProvenanceBanner extends StatelessWidget {
  const ProvenanceBanner({super.key, required this.source});

  final EntropySource source;

  @override
  Widget build(BuildContext context) {
    final isTrue = source == EntropySource.randomOrg;
    final color = isTrue ? AppColors.sage : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(
            isTrue ? Icons.verified_outlined : Icons.warning_amber_rounded,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isTrue
                  ? 'Embaralhado pelo RANDOM.ORG, a partir de ruído '
                        'atmosférico real.'
                  : 'O RANDOM.ORG não respondeu. Este embaralhamento é '
                        'pseudoaleatório, gerado no próprio aparelho.',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A card face, in whichever artwork variant is selected.
class CardFace extends StatelessWidget {
  const CardFace({
    super.key,
    required this.card,
    this.useClassicArt = false,
    this.width,
  });

  final CiganoCard card;
  final bool useClassicArt;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        useClassicArt ? card.classicAsset : card.modernAsset,
        width: width,
        fit: BoxFit.contain,
        // A missing asset must not take the whole reading down with it.
        errorBuilder: (_, _, _) => Container(
          width: width,
          height: (width ?? 80) * 1.53,
          color: AppColors.surfaceRaised,
          alignment: Alignment.center,
          child: Text(
            '${card.number}',
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ),
      ),
    );
  }
}

/// One slot of a spread: label above, card, name below.
class SpreadSlot extends StatelessWidget {
  const SpreadSlot({
    super.key,
    required this.label,
    required this.card,
    required this.onTap,
    this.useClassicArt = false,
    this.isSynthesis = false,
  });

  final String label;
  final CiganoCard card;
  final VoidCallback onTap;
  final bool useClassicArt;
  final bool isSynthesis;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSynthesis ? AppColors.gold : AppColors.textMuted,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 6),
            // Expanded rather than a fixed size: the slot is placed in grids
            // whose aspect ratio varies with the band and the spread, and a
            // rigid image would overflow the tile instead of letterboxing.
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSynthesis
                        ? AppColors.gold.withValues(alpha: 0.85)
                        : Colors.white.withValues(alpha: 0.12),
                    width: isSynthesis ? 1.6 : 1,
                  ),
                ),
                child: CardFace(card: card, useClassicArt: useClassicArt),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${card.number}. ${card.name}',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label/value row used by the numerology and provenance panels.
class DataRow2 extends StatelessWidget {
  const DataRow2({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.emphasise = false,
  });

  final String label;
  final String value;
  final String? detail;
  final bool emphasise;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                  ),
                ),
                if (detail != null)
                  Text(
                    detail!,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      height: 1.3,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: TextStyle(
              color: emphasise ? AppColors.gold : AppColors.textPrimary,
              fontSize: emphasise ? 18 : 14,
              fontWeight: FontWeight.w800,
              fontFeatures: const [],
            ),
          ),
        ],
      ),
    );
  }
}

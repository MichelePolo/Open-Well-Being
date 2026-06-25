import 'package:flutter/material.dart';

/// Etichetta in maiuscoletto spaziato dentro una pill tenue, declinata nel
/// colore dato. Usata per le sezioni della Home (WELLNESS DIARY, CBT) e per i
/// badge categoria·durata degli articoli (es. "ANSIA · 3 MIN").
class SectionBadge extends StatelessWidget {
  const SectionBadge(this.text, this.color, {super.key});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}

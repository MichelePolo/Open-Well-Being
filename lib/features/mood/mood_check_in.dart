import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_button.dart';
import '../../domain/models/mood_entry.dart';
import '../../domain/vocab/mood_score.dart';
import '../../l10n/app_localizations.dart';
import 'add_details_screen.dart';

/// Etichetta localizzata di uno stato d'umore.
String moodLabel(AppLocalizations l10n, MoodScore score) => switch (score) {
      MoodScore.bad => l10n.moodVeryBad,
      MoodScore.no => l10n.moodBad,
      MoodScore.neutral => l10n.moodNeutral,
      MoodScore.good => l10n.moodGood,
      MoodScore.amazing => l10n.moodGreat,
    };

/// Emoji espressiva per ogni stato (più accattivante delle icone outline).
const Map<MoodScore, String> _moodEmoji = {
  MoodScore.bad: '😰',
  MoodScore.no: '😩',
  MoodScore.neutral: '😐',
  MoodScore.good: '😌',
  MoodScore.amazing: '✨',
};

/// Emoji di uno stato d'umore (riusata dal Diario).
String moodEmoji(MoodScore score) => _moodEmoji[score]!;

class MoodCheckIn extends ConsumerStatefulWidget {
  const MoodCheckIn({super.key, this.initial, this.onTalkToEliza});

  /// Umore già registrato oggi (se presente): la pillola lo mostra selezionato
  /// e resta editabile (un nuovo tap aggiorna la stessa entry).
  final MoodEntry? initial;
  final VoidCallback? onTalkToEliza;

  @override
  ConsumerState<MoodCheckIn> createState() => _MoodCheckInState();
}

class _MoodCheckInState extends ConsumerState<MoodCheckIn> {
  MoodEntry? _saved;

  @override
  void initState() {
    super.initState();
    _saved = widget.initial;
  }

  Future<void> _select(MoodScore score) async {
    final current = _saved;
    // Se oggi c'è già un'entry, AGGIORNA (stesso logId, mantiene trigger/diario);
    // altrimenti ne crea una nuova.
    final entry = current != null
        ? current.copyWith(moodScore: score)
        : MoodEntry.create(moodScore: score);
    await ref.read(moodRepositoryProvider).add(entry);
    if (!mounted) return;
    setState(() => _saved = entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            color: AppColors.sunsetStart.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              for (final score in MoodScore.values)
                Expanded(
                  child: _MoodOption(
                    emoji: _moodEmoji[score]!,
                    label: moodLabel(l10n, score),
                    selected: _saved?.moodScore == score,
                    // a selezione fatta, le non-scelte si ingrigiscono/offuscano
                    dimmed: _saved != null && _saved!.moodScore != score,
                    enabled: true, // sempre modificabile
                    onTap: () => _select(score),
                  ),
                ),
            ],
          ),
        ),
        if (_saved != null) ...[
          const SizedBox(height: 12),
          Text(l10n.moodRecorded(moodLabel(l10n, _saved!.moodScore))),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.edit_note),
            label: Text(l10n.moodAddDetails),
            onPressed: () async {
              await Navigator.of(context).push<bool>(MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: Text(l10n.moodDetails)),
                  body: AddDetailsScreen(
                    moodScore: _saved!.moodScore,
                    existingLogId: _saved!.logId,
                  ),
                ),
              ));
              ref.read(refreshTickProvider.notifier).state++;
            },
          ),
          if (_saved!.moodScore == MoodScore.bad || _saved!.moodScore == MoodScore.no) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: l10n.moodTalkToEliza,
                onPressed: widget.onTalkToEliza,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// Singola opzione d'umore: emoji + etichetta. Quando selezionata, una card
/// bianca con bordo terracotta la evidenzia (come da mockup).
class _MoodOption extends StatelessWidget {
  const _MoodOption({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.dimmed,
    required this.enabled,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final bool dimmed;
  final bool enabled;
  final VoidCallback onTap;

  // Matrice di desaturazione (greyscale) per le emoji non selezionate.
  static const ColorFilter _greyscale = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          decoration: selected
              ? BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.terracotta, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                )
              : null,
          child: Opacity(
            opacity: dimmed ? 0.45 : 1.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                dimmed
                    ? ColorFiltered(
                        colorFilter: _greyscale,
                        child: Text(emoji, style: const TextStyle(fontSize: 28)),
                      )
                    : Text(emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: selected ? AppColors.terracotta : scheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

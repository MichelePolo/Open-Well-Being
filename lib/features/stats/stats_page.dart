import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'insight_engine.dart';
import 'stats_engine.dart';

String _rangeLabel(AppLocalizations l10n, StatsRange r) => switch (r) {
      StatsRange.week => l10n.statsWeek,
      StatsRange.month => l10n.statsMonth,
      StatsRange.year => l10n.statsYear,
    };

class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  StatsRange _range = StatsRange.week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.watch(refreshTickProvider);
    final today = DateTime.now();
    final start = statsRangeStart(_range, today);
    final moods = ref.read(moodRepositoryProvider).getInRange(start, today);
    final habits = ref.read(habitRepositoryProvider).getAll();
    final series = _range == StatsRange.year
        ? monthlyMoodAverages(moods, start, today)
        : moodSeries(moods, start, today);
    final streak = currentMoodStreak(moods, today);
    final insights = [
      ...generateInsights(moods: moods, habits: habits, l10n: l10n),
      ...triggerMoodInsights(moods: moods, l10n: l10n),
    ];
    final hasData = series.any((p) => p.average != null);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statsProgress)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final r in StatsRange.values)
                ChoiceChip(
                  label: Text(_rangeLabel(l10n, r)),
                  selected: _range == r,
                  onSelected: (_) => setState(() => _range = r),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(l10n.statsMoodTrend, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (!hasData)
            Text(l10n.statsNoData)
          else
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final p in series)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: Container(
                          height: p.average == null ? 2 : 20 + (p.average! / 5) * 90,
                          color: p.average == null
                              ? Colors.black12
                              : AppColors.terracotta,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          Text(l10n.statsStreak(streak), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 24),
          Text(l10n.statsInsights, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (insights.isEmpty)
            Text(l10n.statsKeepLogging)
          else
            for (final s in insights)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text('• $s'),
              ),
        ],
      ),
    );
  }
}

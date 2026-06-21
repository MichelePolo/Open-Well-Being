import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import 'insight_engine.dart';
import 'stats_engine.dart';

class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  StatsRange _range = StatsRange.week;

  static const _labels = {
    StatsRange.week: 'Settimana',
    StatsRange.month: 'Mese',
    StatsRange.year: 'Anno',
  };

  @override
  Widget build(BuildContext context) {
    ref.watch(refreshTickProvider);
    final today = DateTime.now();
    final start = statsRangeStart(_range, today);
    final moods = ref.read(moodRepositoryProvider).getInRange(start, today);
    final habits = ref.read(habitRepositoryProvider).getAll();
    final series = _range == StatsRange.year
        ? monthlyMoodAverages(moods, start, today)
        : moodSeries(moods, start, today);
    final streak = currentMoodStreak(moods, today);
    final insights = [...generateInsights(moods: moods, habits: habits), ...triggerMoodInsights(moods: moods)];
    final hasData = series.any((p) => p.average != null);

    return Scaffold(
      appBar: AppBar(title: const Text('Progressi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final r in StatsRange.values)
                ChoiceChip(
                  label: Text(_labels[r]!),
                  selected: _range == r,
                  onSelected: (_) => setState(() => _range = r),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Andamento dell\'umore', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (!hasData)
            const Text('— nessun dato nel periodo')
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
          Text('Streak: $streak giorni', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 24),
          Text('I tuoi insight', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (insights.isEmpty)
            const Text('Continua a registrare per scoprire le tue tendenze.')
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

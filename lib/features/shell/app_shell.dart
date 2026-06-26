import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../chat/chat_page.dart';
import '../diary/mood_history_page.dart';
import '../home/home_page.dart';
import '../learn/library_page.dart';
import '../settings/settings_page.dart';
import '../stats/stats_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = [l10n.navHome, l10n.navChat, l10n.navLibrary, l10n.navDiary];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: l10n.settings,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SettingsPage()),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights_outlined),
            tooltip: l10n.navStats,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const StatsPage()),
            ),
          ),
        ],
        title: Text(labels[_index]),
      ),
      // IndexedStack: tutti i tab restano MONTATI → lo stato (es. la
      // conversazione con Eliza) non si azzera cambiando scheda.
      body: IndexedStack(
        index: _index,
        children: [
          HomePage(onTalkToEliza: () => setState(() => _index = 1)),
          const ChatPage(),
          const LibraryPage(),
          const MoodHistoryPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), label: l10n.navHome),
          NavigationDestination(icon: const Icon(Icons.chat_bubble_outline), label: l10n.navChat),
          NavigationDestination(icon: const Icon(Icons.menu_book_outlined), label: l10n.navLibrary),
          NavigationDestination(icon: const Icon(Icons.auto_stories_outlined), label: l10n.navDiary),
        ],
      ),
    );
  }
}

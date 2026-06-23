import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../chat/chat_page.dart';
import '../home/home_page.dart';
import '../learn/library_page.dart';
import '../settings/settings_page.dart';
import '../stats/stats_page.dart';
import 'placeholder_page.dart';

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
    final labels = [l10n.navHome, l10n.navChat, l10n.navLibrary];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.person_outline),
          tooltip: l10n.navProfile,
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
      body: switch (_index) {
        0 => HomePage(onTalkToLivie: () => setState(() => _index = 1)),
        1 => const ChatPage(),
        2 => const LibraryPage(),
        _ => PlaceholderPage(labels[_index]),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), label: l10n.navHome),
          NavigationDestination(icon: const Icon(Icons.chat_bubble_outline), label: l10n.navChat),
          NavigationDestination(icon: const Icon(Icons.menu_book_outlined), label: l10n.navLibrary),
        ],
      ),
    );
  }
}

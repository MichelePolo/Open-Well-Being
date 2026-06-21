import 'package:flutter/material.dart';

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

  static const _labels = ['Home', 'Chat', 'Libreria'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.person_outline),
          tooltip: 'Profilo',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SettingsPage()),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights_outlined),
            tooltip: 'Statistiche',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const StatsPage()),
            ),
          ),
        ],
        title: Text(_labels[_index]),
      ),
      body: switch (_index) {
        0 => HomePage(onTalkToLivie: () => setState(() => _index = 1)),
        1 => const ChatPage(),
        2 => const LibraryPage(),
        _ => PlaceholderPage(_labels[_index]),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Libreria'),
        ],
      ),
    );
  }
}

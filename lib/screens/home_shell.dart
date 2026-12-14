import 'package:flutter/material.dart';

import '../widgets/app_bottom_nav.dart';
import 'placeholder_tab.dart';
import 'schedule_screen.dart';

/// Holds the bottom navigation and the five tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _items = [
    NavItemData(Icons.home_rounded, 'Home'),
    NavItemData(Icons.nightlight_round, 'Sleep'),
    NavItemData(Icons.menu_book_rounded, 'Classes'),
    NavItemData(Icons.alarm_rounded, 'Alarms'),
    NavItemData(Icons.settings_rounded, 'Settings'),
  ];

  int _index = 1; // Sleep

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _items.length; i++)
            i == 1
                ? const ScheduleScreen()
                : PlaceholderTab(title: _items[i].label, icon: _items[i].icon),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        items: _items,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

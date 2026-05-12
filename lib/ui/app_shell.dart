import 'package:flutter/material.dart';
import 'game/game_screen.dart';
import 'settings/settings_screen.dart';
import 'subjects/subjects_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    NavigationRailDestination(
      icon: Icon(Icons.grid_view_rounded),
      label: Text('Jogo'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.library_books_rounded),
      label: Text('Matérias'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.settings_rounded),
      label: Text('Config.'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = [
      const GameScreen(),
      const SubjectsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: Row(
        children: [
          NavigationRail(
            backgroundColor: const Color(0xFF12121F),
            selectedIndex: _selectedIndex,
            onDestinationSelected: (i) => setState(() => _selectedIndex = i),
            labelType: NavigationRailLabelType.all,
            selectedIconTheme:
                const IconThemeData(color: Color(0xFF4F8EF7)),
            selectedLabelTextStyle: const TextStyle(
              color: Color(0xFF4F8EF7),
              fontWeight: FontWeight.bold,
            ),
            unselectedIconTheme:
                const IconThemeData(color: Colors.white38),
            unselectedLabelTextStyle:
                const TextStyle(color: Colors.white38),
            destinations: _destinations,
          ),
          const VerticalDivider(width: 1, color: Color(0xFF2D2D3A)),
          Expanded(child: screens[_selectedIndex]),
        ],
      ),
    );
  }

  void navigateTo(int index) => setState(() => _selectedIndex = index);
}

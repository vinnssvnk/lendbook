import 'package:flutter/material.dart';

import '../../core/widgets/placeholder_screen.dart';
import '../profile/profile_screen.dart';
import 'home_screen.dart';

/// Головна оболонка: нижня панель навігації на смартфоні
/// та навігаційний рейл на широких екранах (планшет, браузер).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  // (назва, іконка, іконка для вибраної вкладки)
  static const _tabs = <(String, IconData, IconData)>[
    ('Головна', Icons.home_outlined, Icons.home),
    ('Позики', Icons.swap_horiz, Icons.swap_horiz),
    ('Контакти', Icons.people_outline, Icons.people),
    ('Профіль', Icons.person_outline, Icons.person),
  ];

  static const _pages = <Widget>[
    HomeScreen(),
    PlaceholderScreen(title: 'Позики'),
    PlaceholderScreen(title: 'Контакти'),
    ProfileScreen(),
  ];

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final body = IndexedStack(index: _index, children: _pages);
    final isWide = MediaQuery.sizeOf(context).width >= 600;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final tab in _tabs)
                  NavigationRailDestination(
                    icon: Icon(tab.$2),
                    selectedIcon: Icon(tab.$3),
                    label: Text(tab.$1),
                  ),
              ],
            ),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          for (final tab in _tabs)
            NavigationDestination(
              icon: Icon(tab.$2),
              selectedIcon: Icon(tab.$3),
              label: tab.$1,
            ),
        ],
      ),
    );
  }
}

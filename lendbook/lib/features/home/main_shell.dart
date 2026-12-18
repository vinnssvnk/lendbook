import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../contacts/bloc/contacts_bloc.dart';
import '../loans/bloc/loans_bloc.dart';

import '../profile/profile_screen.dart';
import 'home_screen.dart';
import '../../core/services/analytics_service.dart';
import '../loans/loans_screen.dart';
import '../contacts/contacts_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  static const _loansIndex = 1;
  static const _profileIndex = 3;

  static const _tabs = <(String, IconData, IconData)>[
    ('Головна', Icons.home_outlined, Icons.home),
    ('Позики', Icons.swap_horiz, Icons.swap_horiz),
    ('Контакти', Icons.people_outline, Icons.people),
    ('Профіль', Icons.person_outline, Icons.person),
  ];

  List<Widget> get _pages => [
    HomeScreen(
      onProfileTap: () => _select(_profileIndex),
      onLoansTap: () => _select(_loansIndex),
    ),
    const LoansScreen(),
    const ContactsScreen(),
    ProfileScreen(),
  ];
  static const _screenNames = <String>['home', 'loans', 'contacts', 'profile'];

  @override
  void initState() {
    super.initState();
    context.read<LoansBloc>().add(const LoansStarted());
    context.read<ContactsBloc>().add(const ContactsStarted());
  }

  void _select(int index) {
    setState(() => _index = index);
    AnalyticsService.logScreen(_screenNames[index]);
  }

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
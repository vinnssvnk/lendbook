import 'package:flutter/material.dart';
import 'package:lendbook/app/auth_gate.dart';
import 'app_theme.dart';
import '../core/services/analytics_service.dart';

class LendBookApp extends StatelessWidget {
  const LendBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LendBook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      navigatorObservers: [AnalyticsService.observer],
      home: const AuthGate(),
    );
  }
}

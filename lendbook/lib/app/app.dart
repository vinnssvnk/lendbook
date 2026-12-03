import 'package:flutter/material.dart';

import '../features/auth/login_screen.dart';
import 'app_theme.dart';

/// Кореневий віджет застосунку.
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
      home: const LoginScreen(),
    );
  }
}

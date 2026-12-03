import 'package:flutter/material.dart';

/// Тема Material 3: палітра генерується з бірюзового кольору (як у макетах).
class AppTheme {
  static const Color _seed = Color(0xFF00696B);

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: brightness,
      ),
    );
  }
}

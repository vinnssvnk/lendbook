import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';


class SettingsRepository {
  static const _remindersKey = 'reminders_enabled';
  static const _themeKey = 'theme_mode';
  final SharedPreferences _prefs;
  const SettingsRepository(this._prefs);
  bool get remindersEnabled => _prefs.getBool(_remindersKey) ?? true;

  Future<void> setRemindersEnabled(bool value) =>
      _prefs.setBool(_remindersKey, value);

  ThemeMode get themeMode {
    final saved = _prefs.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeKey, mode.name);
}
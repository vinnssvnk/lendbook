part of 'settings_cubit.dart';

class SettingsState {
  final ThemeMode themeMode;
  final bool remindersEnabled;

  const SettingsState({
    required this.themeMode,
    required this.remindersEnabled,
  });

  SettingsState copyWith({ThemeMode? themeMode, bool? remindersEnabled}) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    );
  }
}
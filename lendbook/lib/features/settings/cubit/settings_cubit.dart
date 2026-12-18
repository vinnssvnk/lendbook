import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/repositories/settings_repository.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository _repository;

  SettingsCubit(SettingsRepository repository)
      : _repository = repository,
        super(
          SettingsState(
            themeMode: repository.themeMode,
            remindersEnabled: repository.remindersEnabled,
          ),
        );

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode)); 
    await _repository.setThemeMode(mode); 
  }

  Future<void> setRemindersEnabled(bool value) async {
    emit(state.copyWith(remindersEnabled: value));
    await _repository.setRemindersEnabled(value);
  }
}

/// Підписи для тем (використовуються в профілі).
extension ThemeModeLabel on ThemeMode {
  String get label => switch (this) {
        ThemeMode.system => 'Як у системі',
        ThemeMode.light => 'Світла',
        ThemeMode.dark => 'Темна',
      };
}
import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/navigation/app_navigation.dart';
import '../../core/widgets/user_avatar.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import 'package:flutter_bloc/flutter_bloc.dart';
import '../auth/bloc/auth_bloc.dart';
import 'bloc/profile_bloc.dart';
import '../settings/cubit/settings_cubit.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  Future<void> _pickTheme(ThemeMode current) async {
    final picked = await showDialog<ThemeMode>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Тема'),
        children: [
          for (final mode in ThemeMode.values)
            ListTile(
              leading: Icon(mode == current ? Icons.check : null),
              title: Text(mode.label),
              onTap: () => Navigator.of(dialogContext).pop(mode),
            ),
        ],
      ),
    );

    if (picked != null && mounted) {
      context.read<SettingsCubit>().setThemeMode(picked);
    }
  }
  
  Future<void> _sendTestError() async {
    final crashlytics = FirebaseCrashlytics.instance;
    crashlytics.log('Натиснуто кнопку тестової помилки');
    try {
      throw Exception('Тестова помилка для Crashlytics');
    } catch (error, stackTrace) {
      await crashlytics.recordError(
        error,
        stackTrace,
        reason: 'Перевірка інтеграції Crashlytics',
        fatal: false,
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Тестову помилку записано. Перезапустіть застосунок'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final profile = context.watch<ProfileBloc>().state;
    final settings = context.watch<SettingsCubit>().state;  
    final name = profile.name;

    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.medium),
            children: [
              Center(
                child: UserAvatar(
                  photoUrl: profile.photoUrl,
                  name: name,
                  radius: 52,
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              Text(
                name.isEmpty ? 'Без імені' : name,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              Text(
                profile.email,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.medium),
              Center(
                child: FilledButton.tonalIcon(
                  onPressed: () => openScreen(context, const EditProfileScreen()),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Редагувати профіль'),
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Змінити пароль'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openScreen(context, const ChangePasswordScreen()),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_none),
                title: const Text('Нагадування'),
                value: settings.remindersEnabled,
                onChanged: (value) => context
                    .read<SettingsCubit>()
                    .setRemindersEnabled(value),
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode_outlined),
                title: const Text('Тема'),
                trailing: Text(settings.themeMode.label),
                onTap: () => _pickTheme(settings.themeMode),
              ),
              
              const ListTile(
                leading: Icon(Icons.language),
                title: Text('Мова'),
                trailing: Text('Українська'),
              ),
              if (kDebugMode)
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: const Text('Тестова помилка (Crashlytics)'),
                  subtitle: const Text('Лише для перевірки'),
                  onTap: _sendTestError,
                ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.logout, color: scheme.error),
                title: Text(
                  'Вийти з акаунта',
                  style: TextStyle(color: scheme.error),
                ),
                onTap: () => context.read<AuthBloc>().add(const LogoutRequested()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

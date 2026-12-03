import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/data/mock_data.dart';
import '../../core/navigation/app_navigation.dart';
import '../auth/login_screen.dart';
import 'change_password_screen.dart';

/// Екран профілю. Дані hardcoded, «Вийти» повертає на екран входу.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _reminders = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.medium),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 52,
                  backgroundColor: scheme.primaryContainer,
                  child: Text(
                    MockUser.initials,
                    style: theme.textTheme.headlineLarge
                        ?.copyWith(color: scheme.onPrimaryContainer),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.medium),
              Text(
                MockUser.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              Text(
                MockUser.email,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.medium),
              Center(
                child: FilledButton.tonalIcon(
                  onPressed: () {},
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
                value: _reminders,
                onChanged: (value) => setState(() => _reminders = value),
              ),
              const ListTile(
                leading: Icon(Icons.dark_mode_outlined),
                title: Text('Тема'),
                trailing: Text('Як у системі'),
              ),
              const ListTile(
                leading: Icon(Icons.language),
                title: Text('Мова'),
                trailing: Text('Українська'),
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.logout, color: scheme.error),
                title: Text(
                  'Вийти з акаунта',
                  style: TextStyle(color: scheme.error),
                ),
                onTap: () => openScreenAsRoot(context, const LoginScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

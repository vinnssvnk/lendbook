import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_layout.dart';
import '../../core/widgets/primary_button.dart';

/// Екран зміни пароля. Умови до пароля показано статично (без перевірки).
class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  void _changePassword(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Пароль змінено')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Зміна пароля')),
      body: FormLayout(
        children: [
          const Text('Для безпеки введіть поточний пароль, а потім – новий.'),
          const SizedBox(height: AppSpacing.medium),
          const AppTextField(
            label: 'Поточний пароль',
            icon: Icons.lock_outline,
            isPassword: true,
          ),
          const SizedBox(height: AppSpacing.medium),
          const AppTextField(
            label: 'Новий пароль',
            icon: Icons.vpn_key_outlined,
            isPassword: true,
          ),
          const SizedBox(height: AppSpacing.small),
          const _Requirement('Щонайменше 8 символів', done: true),
          const _Requirement('Містить літери та цифри', done: true),
          const _Requirement('Відрізняється від поточного', done: true),
          const _Requirement('Містить спецсимвол (рекомендовано)'),
          const SizedBox(height: AppSpacing.medium),
          const AppTextField(
            label: 'Підтвердіть новий пароль',
            icon: Icons.vpn_key_outlined,
            isPassword: true,
          ),
          const SizedBox(height: AppSpacing.large),
          PrimaryButton(
            label: 'Змінити пароль',
            onPressed: () => _changePassword(context),
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            'Після зміни пароля ви вийдете з інших пристроїв',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Один рядок зі списку умов до пароля.
class _Requirement extends StatelessWidget {
  final String text;
  final bool done;

  const _Requirement(this.text, {this.done = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            done ? Icons.check : Icons.radio_button_unchecked,
            size: 20,
            color: done ? scheme.primary : scheme.outline,
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

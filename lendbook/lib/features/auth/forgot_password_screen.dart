import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_layout.dart';
import '../../core/widgets/primary_button.dart';

/// Екран відновлення пароля. Лист не надсилається – лише показується повідомлення.
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  void _sendLink(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Лист надіслано. Перевірте пошту'),
        action: SnackBarAction(label: 'OK', onPressed: () {}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Відновлення пароля')),
      body: FormLayout(
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.vpn_key_outlined,
                size: 40,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          Text(
            'Забули пароль?',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.small),
          const Text(
            'Введіть email, вказаний під час реєстрації. '
            'Ми надішлемо лист із посиланням для створення нового пароля.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.large),
          const AppTextField(
            label: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpacing.medium),
          PrimaryButton(
            label: 'Надіслати посилання',
            onPressed: () => _sendLink(context),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Повернутися до входу'),
          ),
        ],
      ),
    );
  }
}

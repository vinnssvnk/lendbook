import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/navigation/app_navigation.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_layout.dart';
import '../../core/widgets/primary_button.dart';
import '../home/main_shell.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Екран входу. Без бізнес-логіки: кнопка «Увійти» одразу відкриває головний екран.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: FormLayout(
        children: [
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 40,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            'LendBook',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            'Облік позичених речей',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xlarge),
          const AppTextField(
            label: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpacing.medium),
          const AppTextField(
            label: 'Пароль',
            icon: Icons.lock_outline,
            isPassword: true,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => openScreen(context, const ForgotPasswordScreen()),
              child: const Text('Забули пароль?'),
            ),
          ),
          PrimaryButton(
            label: 'Увійти',
            onPressed: () => openScreenAsRoot(context, const MainShell()),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.medium),
            child: Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.medium),
                  child: Text('або'),
                ),
                Expanded(child: Divider()),
              ],
            ),
          ),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => openScreen(context, const RegisterScreen()),
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Створити акаунт'),
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          Text(
            'Продовжуючи, ви погоджуєтеся з Умовами використання '
            'та Політикою конфіденційності',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/navigation/app_navigation.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_layout.dart';
import '../../core/widgets/primary_button.dart';
import '../home/main_shell.dart';

/// Екран реєстрації. Без валідації та запитів до сервера.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _agree = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Реєстрація')),
      body: FormLayout(
        children: [
          const _PhotoPicker(),
          const SizedBox(height: AppSpacing.large),
          const AppTextField(label: "Ім'я", icon: Icons.person_outline),
          const SizedBox(height: AppSpacing.medium),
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
          const SizedBox(height: AppSpacing.medium),
          const AppTextField(
            label: 'Повторіть пароль',
            icon: Icons.lock_outline,
            isPassword: true,
          ),
          CheckboxListTile(
            value: _agree,
            onChanged: (value) => setState(() => _agree = value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: const Text('Погоджуюся з Умовами використання'),
          ),
          PrimaryButton(
            label: 'Створити акаунт',
            onPressed: _agree
                ? () => openScreenAsRoot(context, const MainShell())
                : null,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Вже маєте акаунт?'),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Увійти'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Місце для фото профілю (вибір фото буде реалізовано пізніше).
class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: scheme.surfaceContainerHighest,
              child: const Icon(Icons.photo_camera_outlined, size: 32),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: scheme.primary,
                child: Icon(Icons.add, size: 18, color: scheme.onPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.small),
        Text(
          "Додати фото профілю (необов'язково)",
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

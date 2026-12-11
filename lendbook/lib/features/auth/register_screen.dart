import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_layout.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/repositories/auth_repository.dart';
import '../../core/utils/validators.dart';



class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _auth = AuthRepository();
  bool _agree = false;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await _auth.signUp(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
      if(!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Реєстрація')),
      body: FormLayout(
        children: [
          const _PhotoPicker(),
          const SizedBox(height: AppSpacing.large),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: "Ім'я",
                  icon: Icons.person_outline,
                  controller: _nameController,
                  validator: Validators.name,
                  enabled: !_loading,
                ),
                const SizedBox(height: AppSpacing.medium),
                AppTextField(
                  label: 'Email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                  validator: Validators.email,
                  enabled: !_loading,
                ),
                const SizedBox(height: AppSpacing.medium),
                AppTextField(
                  label: 'Пароль',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  controller: _passwordController,
                  validator: Validators.newPassword,
                  enabled: !_loading,
                ),
                const SizedBox(height: AppSpacing.medium),
                AppTextField(
                  label: 'Повторіть пароль',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  controller: _confirmController,
                  validator: (value) => Validators.confirmPassword(
                    value,
                    _passwordController.text,
                  ),
                  enabled: !_loading,
                ),
              ],
            ),
          ),
          CheckboxListTile(
            value: _agree,
            onChanged: _loading
                ? null
                : (value) => setState(() => _agree = value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: const Text('Погоджуюся з Умовами використання'),
          ),
          PrimaryButton(
            label: 'Створити акаунт',
            isLoading: _loading,
            onPressed: _agree ? _submit : null,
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

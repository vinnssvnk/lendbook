import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/repositories/auth_repository.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_layout.dart';
import '../../core/widgets/primary_button.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _auth = AuthRepository();
  bool _loading = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validateNewPassword(String? value) {
    final error = Validators.newPassword(value);
    if (error != null) return error;
    if (value == _currentController.text) {
      return 'Новий пароль має відрізнятися від поточного';
    }
    return null;
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await _auth.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароль змінено')),
      );
      Navigator.of(context).pop();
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
      appBar: AppBar(title: const Text('Зміна пароля')),
      body: FormLayout(
        children: [
          const Text('Для безпеки введіть поточний пароль, а потім – новий.'),
          const SizedBox(height: AppSpacing.medium),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Поточний пароль',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  controller: _currentController,
                  validator: Validators.passwordRequired,
                  enabled: !_loading,
                ),
                const SizedBox(height: AppSpacing.medium),
                AppTextField(
                  label: 'Новий пароль',
                  icon: Icons.vpn_key_outlined,
                  isPassword: true,
                  controller: _newController,
                  validator: _validateNewPassword,
                  enabled: !_loading,
                ),
                const SizedBox(height: AppSpacing.medium),
                AppTextField(
                  label: 'Підтвердіть новий пароль',
                  icon: Icons.vpn_key_outlined,
                  isPassword: true,
                  controller: _confirmController,
                  validator: (value) => Validators.confirmPassword(
                    value,
                    _newController.text,
                  ),
                  enabled: !_loading,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          PrimaryButton(
            label: 'Змінити пароль',
            isLoading: _loading,
            onPressed: _changePassword,
          ),
        ],
      ),
    );
  }
}
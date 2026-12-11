import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/repositories/auth_repository.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_layout.dart';
import '../../core/widgets/primary_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _auth = AuthRepository();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }


  Future<void> _sendLink() async{
    if(!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try{
      await _auth.sendPasswordReset(email: _emailController.text);
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Якщо акаунт із таким email існує, ми надіслали лист '
            'із посиланням. Перевірте пошту',
          ),
        ),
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
          Form(
            key: _formKey,
            child: AppTextField(
              label: 'Email',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              controller: _emailController,
              validator: Validators.email,
              enabled: !_loading,
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          PrimaryButton(
            label: 'Надіслати посилання',
            isLoading: _loading,
            onPressed: _sendLink,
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

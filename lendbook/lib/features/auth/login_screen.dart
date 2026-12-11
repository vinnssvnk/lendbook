import 'package:flutter/material.dart';
import 'package:lendbook/core/repositories/auth_repository.dart';
import 'package:lendbook/core/utils/validators.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/navigation/app_navigation.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_layout.dart';
import '../../core/widgets/primary_button.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>{

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AuthRepository();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async{
    if(!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try{
      await _auth.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
    } on AuthException catch(e){
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)), 
      );
    } finally {
      if(mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context){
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
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                  validator: Validators.passwordRequired,
                  enabled: !_loading,
                ),
              ],
            ),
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
            isLoading: _loading,
            onPressed: _submit,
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
        ]
      ),
    );
  }
}

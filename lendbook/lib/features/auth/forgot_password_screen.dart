import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_layout.dart';
import '../../core/widgets/primary_button.dart';
import 'bloc/auth_bloc.dart';
import 'auth_feedback_listener.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendLink() {
    if (!_formKey.currentState!.validate()) return;
    context
        .read<AuthBloc>()
        .add(PasswordResetRequested(_emailController.text));
  }
  
  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthBloc, bool>((bloc) => bloc.state.busy);
    final theme = Theme.of(context);
    return AuthFeedbackListener(
      onFeedback: (feedback) {
        if (!feedback.isError) Navigator.of(context).pop();
      },
      child: Scaffold(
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
                enabled: !busy,
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            PrimaryButton(
              label: 'Надіслати посилання',
              isLoading: busy,
              onPressed: _sendLink,
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Повернутися до входу'),
            ),
          ],
        ),
      ),
    );
  }
}

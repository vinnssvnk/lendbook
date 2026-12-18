import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth_bloc.dart';

class AuthFeedbackListener extends StatelessWidget {
  final Widget child;

  final void Function(AuthFeedback feedback)? onFeedback;

  const AuthFeedbackListener({
    super.key,
    required this.child,
    this.onFeedback,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          current.feedback != null &&
          !identical(previous.feedback, current.feedback),
      listener: (context, state) {
        final feedback = state.feedback!;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(feedback.message)));
        onFeedback?.call(feedback);
      },
      child: child,
    );
  }
}
import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Макет для екранів із формами: прокрутка, відступи та обмеження ширини
/// (щоб форма не розтягувалась на планшеті чи у браузері).
class FormLayout extends StatelessWidget {
  final List<Widget> children;

  const FormLayout({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.large),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

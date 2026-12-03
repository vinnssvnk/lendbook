import 'package:flutter/material.dart';

/// Основна кнопка на всю ширину (висота 48 dp – мінімум для натискання).
/// Якщо onPressed == null, кнопка неактивна.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const PrimaryButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(onPressed: onPressed, child: Text(label)),
    );
  }
}

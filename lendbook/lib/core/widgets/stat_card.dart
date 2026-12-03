import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Картка з лічильником для головного екрана.
class StatCard extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground),
          const SizedBox(height: AppSpacing.small),
          Text(
            '$value',
            style: textTheme.headlineMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(label, style: textTheme.labelMedium?.copyWith(color: foreground)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/loan.dart';

/// Рядок позики для списків: піктограма, назва, контакт, термін і бейдж.
class LoanTile extends StatelessWidget {
  final Loan loan;
  final VoidCallback? onTap;

  const LoanTile({super.key, required this.loan, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(loan.icon, color: scheme.onSecondaryContainer),
      ),
      title: Text(loan.title),
      subtitle: Text('${loan.contact} · ${loan.due}'),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: loan.isOverdue ? scheme.error : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          loan.badge,
          style: TextStyle(
            fontSize: 12,
            color: loan.isOverdue ? scheme.onError : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

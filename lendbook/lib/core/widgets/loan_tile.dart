import 'package:flutter/material.dart';

import '../models/loan.dart';
import '../utils/formatters.dart';

class LoanTile extends StatelessWidget {
  final Loan loan;
  final String contactName;
  final VoidCallback? onTap;

  const LoanTile({
    super.key,
    required this.loan,
    required this.contactName,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final overdue = loan.isOverdue();
    final prefix = loan.direction == LoanDirection.borrowed ? 'від ' : '';
    final dateText = loan.isReturned
        ? 'повернено ${formatDate(loan.returnedAt!)}'
        : 'до ${formatDate(loan.dueDate)}';

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: loan.category.color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(loan.category.icon, color: Colors.black87),
      ),
      title: Text(loan.title),
      subtitle: Text('$prefix$contactName · $dateText'),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: overdue ? scheme.error : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          loan.badge(),
          style: TextStyle(
            fontSize: 12,
            color: overdue ? scheme.onError : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
import '../../core/models/loan.dart';

({String text, bool hasOverdue}) contactSummary(
  List<Loan> loans,
  String contactId,
) {
  final active = loans
      .where((l) => l.contactId == contactId && !l.isReturned)
      .toList();

  if (active.isEmpty) {
    return (text: 'Немає активних позик', hasOverdue: false);
  }

  final lent = active.where((l) => l.direction == LoanDirection.lent).length;
  final borrowed = active.length - lent;
  final overdue = active.where((l) => l.isOverdue()).length;

  final parts = <String>[
    if (lent > 0) 'Ви позичили: $lent',
    if (borrowed > 0) 'Вам позичили: $borrowed',
    if (overdue > 0) 'Прострочено: $overdue',
  ];
  return (text: parts.join(' · '), hasOverdue: overdue > 0);
}
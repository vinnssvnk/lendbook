import 'package:flutter/material.dart';
import '../utils/formatters.dart';

enum LoanDirection { lent, borrowed }

enum LoanCategory {
  tools('Інструменти', Icons.handyman, Color(0xFFFFE0B2)),
  books('Книги', Icons.menu_book, Color(0xFFE1D5F5)),
  electronics('Техніка', Icons.photo_camera, Color(0xFFD2E3FC)),
  outdoor('Туризм і спорт', Icons.hiking, Color(0xFFCDEBC9)),
  games('Ігри', Icons.sports_esports, Color(0xFFD2E3FC)),
  other('Інше', Icons.inventory_2, Color(0xFFE3E9E9));

  final String label;
  final IconData icon;
  final Color color;

  const LoanCategory(this.label, this.icon, this.color);
}

enum ReminderOption {
  none('Без нагадування'),
  dayBefore('За 1 день до терміну'),
  threeDays('За 3 дні до терміну'),
  week('За тиждень до терміну');

  final String label;

  const ReminderOption(this.label);
}

class Loan {
  final String id;
  final String title;
  final LoanCategory category;
  final LoanDirection direction;
  final String contactId;
  final DateTime issueDate;
  final DateTime dueDate;
  final ReminderOption reminder;
  final String note;
  final DateTime? returnedAt;

  const Loan({
    required this.id,
    required this.title,
    required this.category,
    required this.direction,
    required this.contactId,
    required this.issueDate,
    required this.dueDate,
    this.reminder = ReminderOption.dayBefore,
    this.note = '',
    this.returnedAt,
  });

  bool get isReturned => returnedAt != null;

  int daysLeft([DateTime? now]) {
    final t = now ?? DateTime.now();
    final today = DateTime.utc(t.year, t.month, t.day);
    final due = DateTime.utc(dueDate.year, dueDate.month, dueDate.day);
    return due.difference(today).inDays;
  }

  bool isOverdue([DateTime? now]) => !isReturned && daysLeft(now) < 0;

  String badge([DateTime? now]) {
    if (isReturned) return 'Повернено';
    final d = daysLeft(now);
    if (d < 0) return '−${-d} ${pluralDays(-d)}';
    if (d == 0) return 'сьогодні';
    if (d <= 7) return 'через $d ${pluralDays(d)}';
    return '$d ${pluralDays(d)}';
  }

  Loan copyWith({
    String? title,
    LoanCategory? category,
    LoanDirection? direction,
    String? contactId,
    DateTime? issueDate,
    DateTime? dueDate,
    ReminderOption? reminder,
    String? note,
    DateTime? returnedAt,
    bool clearReturnedAt = false,
  }) {
    return Loan(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      direction: direction ?? this.direction,
      contactId: contactId ?? this.contactId,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      reminder: reminder ?? this.reminder,
      note: note ?? this.note,
      returnedAt: clearReturnedAt ? null : (returnedAt ?? this.returnedAt),
    );
  }
}
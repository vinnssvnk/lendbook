import 'package:flutter/widgets.dart';

/// Позика для відображення у списках (поки без бази даних).
class Loan {
  final String title;
  final String contact;
  final String due;
  final String badge;
  final IconData icon;
  final bool isOverdue;

  const Loan({
    required this.title,
    required this.contact,
    required this.due,
    required this.badge,
    required this.icon,
    this.isOverdue = false,
  });
}

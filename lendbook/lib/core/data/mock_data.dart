import 'package:flutter/material.dart';

import '../models/loan.dart';

/// Hardcoded-дані замість запитів до сервера (бізнес-логіка буде пізніше).
class MockUser {
  static const String name = 'Олена Коваль';
  static const String firstName = 'Олена';
  static const String initials = 'ОК';
  static const String email = 'olena.koval@example.com';
  static const String today = 'Четвер, 19 листопада';
}

const overdueLoan = Loan(
  title: 'Дриль Bosch PSB 500',
  contact: 'Андрій Мельник',
  due: 'до 16.11.2026',
  badge: '−3 дні',
  icon: Icons.handyman,
  isOverdue: true,
);

const upcomingLoans = <Loan>[
  Loan(
    title: '«Тіні забутих предків»',
    contact: 'Ірина Бондар',
    due: 'до 22.11.2026',
    badge: 'через 3 дні',
    icon: Icons.menu_book,
  ),
  Loan(
    title: 'Фотоапарат Canon',
    contact: 'від Марко Лисенко',
    due: 'до 25.11.2026',
    badge: 'через 6 днів',
    icon: Icons.photo_camera,
  ),
  Loan(
    title: 'Намет Quechua 2',
    contact: 'Сергій Ткач',
    due: 'до 30.11.2026',
    badge: '11 днів',
    icon: Icons.hiking,
  ),
];

import 'package:flutter/material.dart';

import '../models/contact.dart';

class ContactAvatar extends StatelessWidget {
  final Contact contact;
  final double radius;

  const ContactAvatar({super.key, required this.contact, this.radius = 20});

  static const _palette = <(Color, Color)>[
    (Color(0xFFFFD8C2), Color(0xFF4A2300)),
    (Color(0xFFE1D5F5), Color(0xFF2B1B4A)),
    (Color(0xFFD2E3FC), Color(0xFF0B2F4D)),
    (Color(0xFFFFF3C4), Color(0xFF3D3000)),
    (Color(0xFFCDEBC9), Color(0xFF0F3A12)),
    (Color(0xFFFCE4EC), Color(0xFF4A1028)),
  ];

  @override
  Widget build(BuildContext context) {
    final sum = contact.name.codeUnits.fold<int>(0, (a, b) => a + b);
    final (background, foreground) = _palette[sum % _palette.length];

    return CircleAvatar(
      radius: radius,
      backgroundColor: background,
      child: Text(
        contact.initials,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w500,
          fontSize: radius * 0.9,
        ),
      ),
    );
  }
}
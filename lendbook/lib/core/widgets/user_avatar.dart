import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final String name;
  final double radius;

  const UserAvatar({
    super.key,
    required this.photoUrl,
    required this.name,
    this.radius = 24,
  });

   @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final trimmedName = name.trim();
    final initial = trimmedName.isEmpty ? '?' : trimmedName[0].toUpperCase();
    final url = photoUrl;

    final fallback = Text(
      initial,
      style: TextStyle(
        fontSize: radius * 0.8,
        color: scheme.onPrimaryContainer,
      ),
    );

    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: (url == null || url.isEmpty)
          ? fallback
          : ClipOval(
              child: Image.network(
                url,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => fallback,
              ),
            ),
    );
  }
}

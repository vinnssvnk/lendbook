import 'package:flutter/material.dart';

/// Заглушка для екранів, які буде реалізовано в наступних лабораторних.
class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text('Екран буде реалізовано пізніше')),
    );
  }
}

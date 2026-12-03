import 'package:flutter/material.dart';

/// Відкриває екран поверх поточного (Navigator.push).
void openScreen(BuildContext context, Widget screen) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => screen),
  );
}

/// Відкриває екран і очищає історію переходів (після входу чи виходу).
void openScreenAsRoot(BuildContext context, Widget screen) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => screen),
    (route) => false,
  );
}

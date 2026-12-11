import 'package:flutter/material.dart';

Future<void> openScreen(BuildContext context, Widget screen) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: RouteSettings(name: screen.runtimeType.toString()),
      builder: (_) => screen,
    ),
  );
}

void openScreenAsRoot(BuildContext context, Widget screen) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => screen),
    (route) => false,
  );
}

import 'package:flutter/services.dart';

class AppEnvironment {
  AppEnvironment._();

  static const bool isDev = appFlavor == 'dev';
  static const String appTitle = isDev ? 'LendBook Dev' : 'LendBook';
}
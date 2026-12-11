import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  AnalyticsService._();

  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static final FirebaseAnalyticsObserver observer =
      FirebaseAnalyticsObserver(analytics: _analytics);

  static Future<void> logSignUp() => _analytics.logSignUp(signUpMethod: 'email');

  static Future<void> logLogin() => _analytics.logLogin(loginMethod: 'email');
  static Future<void> logScreen(String name) =>
      _analytics.logScreenView(screenName: name);

  static Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) =>
      _analytics.logEvent(name: name, parameters: parameters);
}
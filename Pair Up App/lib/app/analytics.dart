import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The funnel events PairUp records. No event carries personal data: no names,
/// phone numbers, locations or user ids.
abstract class Analytics {
  /// The profile was saved for the first time (onboarding steps 1–4).
  void signUp();

  /// Onboarding finished, including location.
  void profileComplete();

  /// [direction] is `like`, `pass` or `superlike`.
  void swipe(String direction);

  void match();

  void messageSent();
}

/// Records nothing. Used in tests, and until Firebase is ready.
class NoopAnalytics implements Analytics {
  const NoopAnalytics();

  @override
  void signUp() {}

  @override
  void profileComplete() {}

  @override
  void swipe(String direction) {}

  @override
  void match() {}

  @override
  void messageSent() {}
}

/// Sends the events to Firebase Analytics.
class FirebaseAnalyticsService implements Analytics {
  FirebaseAnalyticsService([FirebaseAnalytics? analytics])
    : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  void _log(String name, [Map<String, Object>? parameters]) {
    // Analytics must never break the app; a failed event is simply dropped.
    _analytics.logEvent(name: name, parameters: parameters).ignore();
  }

  @override
  void signUp() => _log('sign_up');

  @override
  void profileComplete() => _log('profile_complete');

  @override
  void swipe(String direction) => _log('swipe', {'direction': direction});

  @override
  void match() => _log('match');

  @override
  void messageSent() => _log('message_sent');
}

/// Overridden with [FirebaseAnalyticsService] in `main.dart`.
final analyticsProvider = Provider<Analytics>((ref) => const NoopAnalytics());

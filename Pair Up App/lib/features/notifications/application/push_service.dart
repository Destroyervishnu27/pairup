import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/strings.dart';

/// Where a tapped notification leads, from the `data` the Functions attach.
String? routeForPush(Map<String, dynamic> data) {
  final matchId = data['matchId'];
  return switch (data['type']) {
    'message' when matchId is String && matchId.isNotEmpty => Routes.chat(matchId),
    'match' when matchId is String && matchId.isNotEmpty => Routes.match(matchId),
    'superlike' => Routes.discover,
    _ => null,
  };
}

/// A push that arrived while the app was open.
class ForegroundPush {
  const ForegroundPush({required this.title, required this.body, required this.data});

  final String title;
  final String body;
  final Map<String, dynamic> data;
}

/// The device side of push: permission, the FCM token, incoming messages and
/// showing a notification while the app is open. Wraps firebase_messaging and
/// flutter_local_notifications so the logic above it can be tested.
abstract class PushGateway {
  /// Asks for permission; returns whether notifications are allowed.
  Future<bool> requestPermission();

  Future<String?> getToken();

  Stream<String> get onTokenRefresh;

  /// Pushes received while the app is in the foreground.
  Stream<ForegroundPush> get onForegroundPush;

  /// The `data` of each notification the user taps, including the one that
  /// launched the app.
  Stream<Map<String, dynamic>> get onPushTapped;

  /// Shows a notification for a push that arrived in the foreground.
  Future<void> show(ForegroundPush push);
}

/// Production [PushGateway].
class FirebasePushGateway implements PushGateway {
  FirebasePushGateway({FirebaseMessaging? messaging, FlutterLocalNotificationsPlugin? local})
    : _messaging = messaging ?? FirebaseMessaging.instance,
      _local = local ?? FlutterLocalNotificationsPlugin();

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _local;
  final _taps = StreamController<Map<String, dynamic>>.broadcast();
  bool _initialized = false;
  int _nextId = 0;

  static const _channel = AndroidNotificationChannel(
    'pairup_activity',
    Strings.notificationChannelName,
    description: Strings.notificationChannelDescription,
    importance: Importance.high,
  );

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;

    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is requested through firebase_messaging instead.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null) _taps.add(_decode(payload));
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    FirebaseMessaging.onMessageOpenedApp.listen((message) => _taps.add(message.data));
    final launch = await _messaging.getInitialMessage();
    if (launch != null) _taps.add(launch.data);
  }

  // The payload carries only the routing keys: "type|matchId".
  static String _encode(Map<String, dynamic> data) => '${data['type'] ?? ''}|${data['matchId'] ?? ''}';

  static Map<String, dynamic> _decode(String payload) {
    final parts = payload.split('|');
    return {'type': parts.first, if (parts.length > 1) 'matchId': parts[1]};
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> getToken() => _messaging.getToken();

  @override
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  Stream<ForegroundPush> get onForegroundPush => FirebaseMessaging.onMessage
      .where((message) => message.notification != null)
      .map(
        (message) => ForegroundPush(
          title: message.notification!.title ?? Strings.appName,
          body: message.notification!.body ?? '',
          data: message.data,
        ),
      );

  @override
  Stream<Map<String, dynamic>> get onPushTapped => _taps.stream;

  @override
  Future<void> show(ForegroundPush push) async {
    await _ensureInitialized();
    await _local.show(
      id: _nextId++,
      title: push.title,
      body: push.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: _encode(push.data),
    );
  }
}

final pushGatewayProvider = Provider<PushGateway>((ref) => FirebasePushGateway());

/// Keeps this device registered for pushes while a user is signed in, shows
/// foreground notifications and opens the right screen when one is tapped.
class PushService {
  PushService(this._ref);

  final Ref _ref;
  final _subscriptions = <StreamSubscription<Object?>>[];
  String? _uid;
  String? _token;

  PushGateway get _gateway => _ref.read(pushGatewayProvider);

  /// Registers this device for [uid]. Safe to call more than once.
  Future<void> register(String uid) async {
    if (_uid == uid) return;
    await _cancelSubscriptions();
    _uid = uid;

    try {
      if (!await _gateway.requestPermission()) return;
      await _saveToken(await _gateway.getToken());
    } on Exception {
      // Push is optional: without it the app still works, just without alerts.
      return;
    }

    _subscriptions
      ..add(_gateway.onTokenRefresh.listen(_saveToken))
      ..add(_gateway.onForegroundPush.listen(_onForegroundPush))
      ..add(_gateway.onPushTapped.listen(_open));
  }

  Future<void> _saveToken(String? token) async {
    final uid = _uid;
    if (uid == null || token == null || token == _token) return;
    final users = _ref.read(userRepositoryProvider);
    final previous = _token;
    _token = token;
    if (previous != null) await users.removeFcmToken(uid, previous);
    await users.addFcmToken(uid, token);
  }

  void _onForegroundPush(ForegroundPush push) {
    // No alert for the conversation the user is already looking at.
    final route = routeForPush(push.data);
    if (route != null && route == _currentLocation && push.data['type'] == 'message') return;
    _gateway.show(push).ignore();
  }

  String? get _currentLocation =>
      _ref.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

  void _open(Map<String, dynamic> data) {
    final route = routeForPush(data);
    if (route != null && route != _currentLocation) _ref.read(routerProvider).push(route);
  }

  /// Forgets this device's token so a signed-out device gets no pushes.
  /// Call it before signing out, while the user may still write their data.
  Future<void> unregister() async {
    final uid = _uid;
    final token = _token;
    await _cancelSubscriptions();
    _uid = null;
    _token = null;
    if (uid == null || token == null) return;
    try {
      await _ref.read(userRepositoryProvider).removeFcmToken(uid, token);
    } on Exception {
      // The token is dropped by the server once FCM reports it as unregistered.
    }
  }

  Future<void> _cancelSubscriptions() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }
}

final pushServiceProvider = Provider<PushService>((ref) {
  final service = PushService(ref);
  ref.onDispose(service._cancelSubscriptions);
  return service;
});

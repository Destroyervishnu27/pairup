import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_app/app/router.dart';
import 'package:pairup_app/app/session.dart';
import 'package:pairup_app/app/sign_out.dart';
import 'package:pairup_app/features/notifications/application/push_service.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../fakes.dart';

class FakePushGateway implements PushGateway {
  bool allowed = true;
  String? token = 'token-1';
  final shown = <ForegroundPush>[];
  final _refresh = StreamController<String>.broadcast();
  final _foreground = StreamController<ForegroundPush>.broadcast();
  final _taps = StreamController<Map<String, dynamic>>.broadcast();

  void refreshToken(String token) => _refresh.add(token);

  void receive(ForegroundPush push) => _foreground.add(push);

  void tap(Map<String, dynamic> data) => _taps.add(data);

  @override
  Future<bool> requestPermission() async => allowed;

  @override
  Future<String?> getToken() async => token;

  @override
  Stream<String> get onTokenRefresh => _refresh.stream;

  @override
  Stream<ForegroundPush> get onForegroundPush => _foreground.stream;

  @override
  Stream<Map<String, dynamic>> get onPushTapped => _taps.stream;

  @override
  Future<void> show(ForegroundPush push) async => shown.add(push);
}

void main() {
  late FakeFirebaseFirestore db;
  late FakePushGateway gateway;
  late FakeAuthRepository auth;

  Future<List<Object?>> savedTokens() async {
    final doc = await db.doc('users/me/private/data').get();
    return (doc.data()?['fcmTokens'] as List<Object?>?) ?? const [];
  }

  /// Lets stream events and their Firestore writes finish.
  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 10));

  ProviderContainer container() {
    final container = ProviderContainer(
      overrides: [
        firestoreProvider.overrideWithValue(db),
        pushGatewayProvider.overrideWithValue(gateway),
        authRepositoryProvider.overrideWithValue(auth),
        sessionStatusProvider.overrideWithValue(SessionStatus.ready),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    db = FakeFirebaseFirestore();
    gateway = FakePushGateway();
    auth = FakeAuthRepository();
  });

  group('routeForPush', () {
    test('opens the chat for a message and the match screen for a match', () {
      expect(routeForPush({'type': 'message', 'matchId': 'a_b'}), Routes.chat('a_b'));
      expect(routeForPush({'type': 'match', 'matchId': 'a_b'}), Routes.match('a_b'));
      expect(routeForPush({'type': 'superlike'}), Routes.discover);
    });

    test('ignores anything it does not recognise', () {
      expect(routeForPush({'type': 'broadcast'}), isNull);
      expect(routeForPush({'type': 'message'}), isNull);
      expect(routeForPush({'type': 'message', 'matchId': ''}), isNull);
      expect(routeForPush(const {}), isNull);
    });
  });

  group('PushService', () {
    test('saves the device token after permission is granted', () async {
      await container().read(pushServiceProvider).register('me');
      expect(await savedTokens(), ['token-1']);
    });

    test('saves nothing when permission is denied', () async {
      gateway.allowed = false;
      await container().read(pushServiceProvider).register('me');
      expect(await savedTokens(), isEmpty);
    });

    test('registering twice keeps a single token', () async {
      final service = container().read(pushServiceProvider);
      await service.register('me');
      await service.register('me');
      expect(await savedTokens(), ['token-1']);
    });

    test('a refreshed token replaces the old one', () async {
      await container().read(pushServiceProvider).register('me');
      gateway.refreshToken('token-2');
      await settle();

      expect(await savedTokens(), ['token-2']);
    });

    test('a foreground push is shown as a notification', () async {
      await container().read(pushServiceProvider).register('me');
      gateway.receive(
        const ForegroundPush(
          title: 'Aanya',
          body: 'Coffee to swap tips?',
          data: {'type': 'message', 'matchId': 'aanya_me'},
        ),
      );
      await settle();

      expect(gateway.shown.single.title, 'Aanya');
    });

    test('unregister forgets the token and stops listening', () async {
      final service = container().read(pushServiceProvider);
      await service.register('me');
      await service.unregister();
      expect(await savedTokens(), isEmpty);

      gateway.refreshToken('token-2');
      await settle();
      expect(await savedTokens(), isEmpty);
    });

    test('signing out forgets the token before leaving', () async {
      final c = container();
      await c.read(pushServiceProvider).register('me');

      await c.read(signOutProvider)();

      expect(await savedTokens(), isEmpty);
      expect(auth.signOuts, 1);
    });
  });
}

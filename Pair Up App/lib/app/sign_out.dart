import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../features/notifications/application/push_service.dart';

/// Signs the user out of the app.
///
/// The push token is forgotten first, while the user can still write their own
/// data, so a signed-out device stops receiving their notifications.
final signOutProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    await ref.read(pushServiceProvider).unregister();
    await ref.read(authRepositoryProvider).signOut();
  };
});

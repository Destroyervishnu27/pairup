import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/admin_settings.dart';
import '../models/app_user.dart';
import '../models/private_profile.dart';
import '../services/auth_repository.dart';
import 'repository_providers.dart';

part 'session_providers.g.dart';

/// The signed-in Firebase user, or null when signed out.
@Riverpod(keepAlive: true)
Stream<User?> authState(Ref ref) => ref.watch(authRepositoryProvider).authStateChanges();

/// Uid of the signed-in user, or null when signed out or still loading.
@Riverpod(keepAlive: true)
String? currentUid(Ref ref) => ref.watch(authStateProvider).value?.uid;

/// Public profile of the signed-in user; null before onboarding has created it.
@Riverpod(keepAlive: true)
Stream<AppUser?> currentUserProfile(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
}

/// Admin role of the signed-in user, read from the id token; null for normal users.
@Riverpod(keepAlive: true)
Future<AdminRole?> adminRole(Ref ref) async {
  if (ref.watch(currentUidProvider) == null) return null;
  return ref.watch(authRepositoryProvider).adminRole();
}

/// Public profile of any user, for cards, match lists and chat headers.
@riverpod
Stream<AppUser?> userProfile(Ref ref, String uid) =>
    ref.watch(userRepositoryProvider).watchUser(uid);

/// Private data of the signed-in user (like counter, FCM tokens); null when signed out.
@Riverpod(keepAlive: true)
Stream<PrivateProfile?> currentPrivateProfile(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchPrivate(uid);
}

/// App-wide settings: daily like limit, minimum age, minimum app version.
@Riverpod(keepAlive: true)
Stream<AdminSettings> appSettings(Ref ref) => ref.watch(adminRepositoryProvider).watchSettings();

/// Where an admin app stands: still loading, signed out, or signed in with a role.
enum AdminSessionStatus { loading, signedOut, ready }

/// Drives the admin apps' routing. An account without an admin role is never
/// `ready`: `AuthRepository.signInAdmin` signs it out again.
@Riverpod(keepAlive: true)
AdminSessionStatus adminSession(Ref ref) {
  final auth = ref.watch(authStateProvider);
  if (auth.isLoading && !auth.hasValue) return AdminSessionStatus.loading;
  if (auth.value == null) return AdminSessionStatus.signedOut;

  final role = ref.watch(adminRoleProvider);
  if (role.isLoading && !role.hasValue) return AdminSessionStatus.loading;
  return role.value == null ? AdminSessionStatus.signedOut : AdminSessionStatus.ready;
}

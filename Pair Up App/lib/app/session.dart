import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

/// Where the signed-in user stands; drives the router redirects.
enum SessionStatus {
  /// Auth state or the profile is still loading.
  loading,
  signedOut,

  /// Signed in, but onboarding is not finished (`profileComplete` is false).
  needsOnboarding,

  /// Signed in with a complete profile.
  ready,

  /// The account was banned by a moderator.
  banned,
}

/// Pure mapping from auth and profile state to a [SessionStatus].
SessionStatus sessionStatusFrom({
  required bool authLoading,
  required bool signedIn,
  required bool profileLoading,
  required AppUser? profile,
}) {
  if (authLoading) return SessionStatus.loading;
  if (!signedIn) return SessionStatus.signedOut;
  if (profileLoading) return SessionStatus.loading;
  if (profile == null) return SessionStatus.needsOnboarding;
  if (profile.isBanned) return SessionStatus.banned;
  return profile.profileComplete ? SessionStatus.ready : SessionStatus.needsOnboarding;
}

final sessionStatusProvider = Provider<SessionStatus>((ref) {
  final auth = ref.watch(authStateProvider);
  final profile = ref.watch(currentUserProfileProvider);
  return sessionStatusFrom(
    authLoading: auth.isLoading && !auth.hasValue,
    signedIn: auth.value != null,
    profileLoading: profile.isLoading && !profile.hasValue,
    profile: profile.value,
  );
});

/// True after a banned user was signed out, so the login screen can explain why.
class BannedNotice extends Notifier<bool> {
  @override
  bool build() => false;

  void show() => state = true;

  void dismiss() => state = false;
}

final bannedNoticeProvider = NotifierProvider<BannedNotice, bool>(BannedNotice.new);

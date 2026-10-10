import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/otp_screen.dart';
import '../features/auth/presentation/phone_screen.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/chat/presentation/chat_screen.dart';
import '../features/discover/presentation/discover_screen.dart';
import '../features/discover/presentation/profile_detail_screen.dart';
import '../features/matches/presentation/match_screen.dart';
import '../features/matches/presentation/matches_screen.dart';
import '../features/onboarding/presentation/location_permission_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/profile/presentation/edit_profile_screen.dart';
import '../features/profile/presentation/my_profile_screen.dart';
import '../features/settings/presentation/account_settings_screen.dart';
import '../features/settings/presentation/discovery_settings_screen.dart';
import '../widgets/home_shell.dart';
import 'session.dart';

/// Route paths of the PairUp app.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const phone = '/login/phone';
  static const otp = '/login/otp';
  static const onboarding = '/onboarding';
  static const location = '/onboarding/location';
  static const discover = '/discover';
  static const matches = '/matches';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const discoverySettings = '/settings/discovery';
  static const accountSettings = '/settings/account';

  static String userDetail(String uid) => '/user/$uid';
  static String match(String matchId) => '/match/$matchId';
  static String chat(String matchId) => '/chat/$matchId';

  static bool _isAuthRoute(String location) => location.startsWith(login);
  static bool _isOnboardingRoute(String location) => location.startsWith(onboarding);
}

/// Where to send the user from [location] given the session [status]; null to stay.
String? redirectFor({required SessionStatus status, required String location}) {
  switch (status) {
    case SessionStatus.loading:
      return location == Routes.splash ? null : Routes.splash;
    case SessionStatus.signedOut:
    case SessionStatus.banned:
      return Routes._isAuthRoute(location) ? null : Routes.login;
    case SessionStatus.needsOnboarding:
      return Routes._isOnboardingRoute(location) ? null : Routes.onboarding;
    case SessionStatus.ready:
      final leaving =
          location == Routes.splash ||
          Routes._isAuthRoute(location) ||
          Routes._isOnboardingRoute(location);
      return leaving ? Routes.discover : null;
  }
}

/// App router with auth and onboarding redirects.
final routerProvider = Provider<GoRouter>((ref) {
  final status = ValueNotifier(ref.read(sessionStatusProvider));
  ref
    ..listen(sessionStatusProvider, (_, next) {
      if (next == SessionStatus.banned) {
        // Banned users are signed out and told why on the login screen.
        ref.read(bannedNoticeProvider.notifier).show();
        ref.read(authRepositoryProvider).signOut();
      }
      status.value = next;
    })
    ..onDispose(status.dispose);

  return GoRouter(
    initialLocation: Routes.splash,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: status,
    redirect: (context, state) =>
        redirectFor(status: status.value, location: state.matchedLocation),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.phone, builder: (_, _) => const PhoneScreen()),
      GoRoute(path: Routes.otp, builder: (_, _) => const OtpScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: Routes.location, builder: (_, _) => const LocationPermissionScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.discover, builder: (_, _) => const DiscoverScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.matches, builder: (_, _) => const MatchesScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.profile, builder: (_, _) => const MyProfileScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/user/:uid',
        builder: (_, state) => ProfileDetailScreen(uid: state.pathParameters['uid']!),
      ),
      GoRoute(
        path: '/match/:matchId',
        builder: (_, state) => MatchScreen(matchId: state.pathParameters['matchId']!),
      ),
      GoRoute(
        path: '/chat/:matchId',
        builder: (_, state) => ChatScreen(matchId: state.pathParameters['matchId']!),
      ),
      GoRoute(
        path: Routes.discoverySettings,
        builder: (_, _) => const DiscoverySettingsScreen(),
      ),
      GoRoute(path: Routes.accountSettings, builder: (_, _) => const AccountSettingsScreen()),
      GoRoute(path: Routes.editProfile, builder: (_, _) => const EditProfileScreen()),
    ],
  );
});

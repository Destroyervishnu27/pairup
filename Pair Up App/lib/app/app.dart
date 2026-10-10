import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../widgets/update_required_screen.dart';
import 'app_info.dart';
import 'router.dart';
import 'session.dart';
import 'strings.dart';

/// True when an admin has raised the minimum app version above this build.
///
/// Settings can only be read while signed in, so the gate applies from the
/// moment the user is signed in.
final updateRequiredProvider = Provider<bool>((ref) {
  final status = ref.watch(sessionStatusProvider);
  if (status == SessionStatus.signedOut || status == SessionStatus.loading) return false;
  final minimum = ref.watch(appSettingsProvider).value?.minAppVersion ?? '';
  return AppVersion.isBelow(AppInfo.version, minimum);
});

/// Root widget of the PairUp app.
class PairUpApp extends ConsumerWidget {
  const PairUpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateRequired = ref.watch(updateRequiredProvider);

    return MaterialApp.router(
      title: Strings.appName,
      debugShowCheckedModeBanner: false,
      theme: PairUpTheme.light(),
      routerConfig: ref.watch(routerProvider),
      // The version gate sits above every route, so nothing behind it is usable.
      builder: (context, child) =>
          updateRequired ? const UpdateRequiredScreen() : child ?? const SizedBox.shrink(),
    );
  }
}

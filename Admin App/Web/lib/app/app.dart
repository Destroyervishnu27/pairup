import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import 'router.dart';
import 'strings.dart';

/// Root widget of the PairUp Admin web panel.
class PairUpAdminWebApp extends ConsumerWidget {
  const PairUpAdminWebApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: Strings.appName,
      debugShowCheckedModeBanner: false,
      theme: PairUpTheme.light(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

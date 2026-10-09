import 'package:flutter/material.dart';
import 'package:pairup_shared/pairup_shared.dart';

import 'strings.dart';

/// Root widget of the PairUp Admin mobile app.
///
/// Placeholder home: the tab shell arrives in task 8.4.
class PairUpAdminApp extends StatelessWidget {
  const PairUpAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Strings.appName,
      debugShowCheckedModeBanner: false,
      theme: PairUpTheme.light(),
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PairUpLogo(size: 72),
              const SizedBox(height: 16),
              Text(Strings.appName, style: PairUpTextStyles.heading),
            ],
          ),
        ),
      ),
    );
  }
}

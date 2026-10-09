import 'package:flutter/material.dart';

import 'strings.dart';

/// Root widget of the PairUp Admin mobile app.
///
/// Placeholder shell: the PairUp theme arrives in task 1.4 and the tab shell in 8.4.
class PairUpAdminApp extends StatelessWidget {
  const PairUpAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: Strings.appName,
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Text(Strings.appName))),
    );
  }
}

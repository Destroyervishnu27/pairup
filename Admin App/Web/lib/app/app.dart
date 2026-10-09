import 'package:flutter/material.dart';

import 'strings.dart';

/// Root widget of the PairUp Admin web panel.
///
/// Placeholder shell: the PairUp theme arrives in task 1.4 and the sidebar shell in 8.3.
class PairUpAdminWebApp extends StatelessWidget {
  const PairUpAdminWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: Strings.appName,
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Text(Strings.appName))),
    );
  }
}

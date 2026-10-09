import 'package:flutter/material.dart';

import 'strings.dart';

/// Root widget of the PairUp app.
///
/// Placeholder shell: the PairUp theme arrives in task 1.4 and the router in 3.1.
class PairUpApp extends StatelessWidget {
  const PairUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: Strings.appName,
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Text(Strings.appName))),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../app/strings.dart';
import '../../../widgets/coming_soon_view.dart';

/// Real-time chat (task 6.1). Placeholder until that task is built.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.chatTitle)),
      body: const ComingSoonView(title: Strings.chatTitle),
    );
  }
}

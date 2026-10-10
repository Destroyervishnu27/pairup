import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

/// Report, block and unmatch actions, available on profiles and in chat.
class SafetyController {
  SafetyController(this._ref);

  final Ref _ref;

  String? get _uid => _ref.read(currentUidProvider);

  /// Sends a report to the moderators. Returns false when it could not be sent.
  Future<bool> report({
    required String reportedId,
    required ReportReason reason,
    String details = '',
    String? matchId,
  }) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _ref
          .read(reportRepositoryProvider)
          .createReport(
            reporterId: uid,
            reportedId: reportedId,
            reason: reason,
            details: details,
            matchId: matchId,
          );
      return true;
    } on Exception {
      return false;
    }
  }

  /// Blocks [blockedId]: both users disappear for each other, and any match
  /// between them ends.
  Future<bool> block(String blockedId) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _ref.read(blockRepositoryProvider).block(blockerId: uid, blockedId: blockedId);
    } on Exception {
      return false;
    }
    await _endMatchIfAny(matchIdFor(uid, blockedId));
    return true;
  }

  /// Ends a match; the chat disappears for both users.
  Future<bool> unmatch(String matchId) async {
    try {
      await _ref.read(matchRepositoryProvider).unmatch(matchId);
      return true;
    } on Exception {
      return false;
    }
  }

  Future<void> _endMatchIfAny(String matchId) async {
    try {
      await _ref.read(matchRepositoryProvider).unmatch(matchId);
    } on FirebaseException {
      // No match between the two users; there is nothing to end.
    }
  }
}

final safetyControllerProvider = Provider<SafetyController>(SafetyController.new);

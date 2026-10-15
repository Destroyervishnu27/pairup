import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

/// Active matches of the signed-in user, most recent conversation first.
final matchesProvider = StreamProvider<List<Match>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(matchRepositoryProvider).watchMatches(uid);
});

/// One match, kept live for the match and chat screens.
final matchProvider = StreamProvider.autoDispose.family<Match?, String>(
  (ref, matchId) => ref.watch(matchRepositoryProvider).watchMatch(matchId),
);

/// Total unread messages across all matches, for the Matches tab badge.
final unreadCountProvider = Provider<int>((ref) {
  final uid = ref.watch(currentUidProvider);
  final matches = ref.watch(matchesProvider).value;
  if (uid == null || matches == null) return 0;
  return matches
      .where((match) => !match.isHiddenFor(uid))
      .fold(0, (total, match) => total + match.unreadFor(uid));
});

/// Detects matches created while the app is open, so the "It's a Match"
/// screen can be shown. Matches that already existed at startup are ignored.
class NewMatchWatcher extends Notifier<String?> {
  Set<String>? _known;

  @override
  String? build() {
    _known = null;
    ref.listen(matchesProvider, (_, next) {
      final matches = next.value;
      if (matches == null) return;

      final ids = {for (final match in matches) match.id};
      final known = _known;
      _known = ids;
      // The first list is the starting point, not news.
      if (known == null) return;

      for (final match in matches) {
        if (!known.contains(match.id) && match.isNew) {
          state = match.id;
          return;
        }
      }
    }, fireImmediately: true);
    return null;
  }

  /// Called once the match screen has been opened for [matchId].
  void markShown(String matchId) {
    if (state == matchId) state = null;
  }
}

/// Id of a match that was just created and has not been celebrated yet.
final newMatchProvider = NotifierProvider<NewMatchWatcher, String?>(NewMatchWatcher.new);

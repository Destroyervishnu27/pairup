import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/analytics.dart';

/// What the Discover screen should show.
enum DiscoverStatus {
  loading,

  /// [DiscoverState.cards] holds the current deck.
  ready,

  /// Nobody is left nearby for the current filters.
  empty,
  error,
}

class DiscoverState {
  const DiscoverState({
    this.status = DiscoverStatus.loading,
    this.cards = const [],
    this.deckId = 0,
    this.likeLimitHit = 0,
  });

  final DiscoverStatus status;

  /// The deck on screen, at most [DiscoverController.batchSize] cards.
  final List<DiscoverCandidate> cards;

  /// Changes whenever a new deck is dealt, so the card stack rebuilds from the top.
  final int deckId;

  /// Increases each time a like is refused for the daily limit, so the screen
  /// can tell the user every time.
  final int likeLimitHit;

  DiscoverState copyWith({
    DiscoverStatus? status,
    List<DiscoverCandidate>? cards,
    int? deckId,
    int? likeLimitHit,
  }) {
    return DiscoverState(
      status: status ?? this.status,
      cards: cards ?? this.cards,
      deckId: deckId ?? this.deckId,
      likeLimitHit: likeLimitHit ?? this.likeLimitHit,
    );
  }
}

/// Deals Discover cards in batches and records swipes.
///
/// Cards are loaded 20 at a time; when 5 are left the next batch is prepared,
/// and it is dealt once the current deck is finished.
class DiscoverController extends Notifier<DiscoverState> {
  static const batchSize = 20;
  static const prefetchThreshold = 5;

  /// Filtered people not dealt yet.
  final _pool = <DiscoverCandidate>[];

  /// Everyone swiped in this session, added to the server-side exclusions.
  final _swipedThisSession = <String>{};
  List<DiscoverCandidate>? _nextBatch;
  bool _prefetching = false;
  int _swipedInDeck = 0;

  @override
  DiscoverState build() {
    // A change of filters or location starts a fresh search. Other profile
    // changes (bio, photos, last active) must not disturb the deck.
    ref.listen(currentUserProfileProvider.select((profile) => searchKey(profile.value)), (
      previous,
      next,
    ) {
      if (previous != next) reload();
    });
    Future.microtask(reload);
    return const DiscoverState();
  }

  /// Everything about [user] that changes who Discover should show, as one
  /// comparable value.
  static String? searchKey(AppUser? user) {
    if (user == null) return null;
    return [
      user.ageRange.min,
      user.ageRange.max,
      user.maxDistanceKm,
      [for (final gender in user.interestedIn) gender.name].join(','),
      user.geohash,
    ].join('|');
  }

  /// Searches again from scratch.
  Future<void> reload() async {
    _pool.clear();
    _nextBatch = null;
    _swipedInDeck = 0;
    state = state.copyWith(status: DiscoverStatus.loading, cards: const []);

    try {
      await _refillPool();
      _deal(_takeBatch());
    } on Exception {
      state = state.copyWith(status: DiscoverStatus.error);
    }
  }

  Future<void> _refillPool() async {
    final viewer = ref.read(currentUserProfileProvider).value;
    final uid = ref.read(currentUidProvider);
    if (viewer == null || uid == null) return;

    final excluded = await Future.wait([
      ref.read(swipeRepositoryProvider).swipedUids(uid),
      ref.read(matchRepositoryProvider).matchedUids(uid),
      ref.read(blockRepositoryProvider).hiddenUids(uid),
    ]);
    final candidates = await ref
        .read(discoveryRepositoryProvider)
        .fetchCandidates(
          viewer: viewer,
          excludedUids: {...excluded.expand((uids) => uids), ..._swipedThisSession},
        );
    _pool
      ..clear()
      ..addAll(candidates);
  }

  List<DiscoverCandidate> _takeBatch() {
    final count = _pool.length < batchSize ? _pool.length : batchSize;
    final batch = _pool.sublist(0, count);
    _pool.removeRange(0, count);
    return batch;
  }

  void _deal(List<DiscoverCandidate> batch) {
    _swipedInDeck = 0;
    state = state.copyWith(
      status: batch.isEmpty ? DiscoverStatus.empty : DiscoverStatus.ready,
      cards: batch,
      deckId: state.deckId + 1,
    );
  }

  /// True when another like would go over the daily limit.
  bool get isLikeLimitReached {
    final limit = ref.read(appSettingsProvider).value?.dailyLikeLimit;
    final private = ref.read(currentPrivateProfileProvider).value;
    if (limit == null || private == null) return false;
    return private.likesInWindow() >= limit;
  }

  /// Records a swipe on the card at [index] of the current deck.
  ///
  /// Returns false when the swipe must be undone on screen: a like or super
  /// like over the daily limit. Passes are always allowed.
  bool swipe(int index, SwipeDirection direction) {
    final uid = ref.read(currentUidProvider);
    if (uid == null || index < 0 || index >= state.cards.length) return false;

    if (direction.isPositive && isLikeLimitReached) {
      state = state.copyWith(likeLimitHit: state.likeLimitHit + 1);
      return false;
    }

    final target = state.cards[index].user.id;
    _swipedThisSession.add(target);
    _swipedInDeck++;
    ref.read(analyticsProvider).swipe(direction.name);
    // Fire and forget: the card has already left the screen. A failed write
    // only means the person may be shown again later.
    ref
        .read(swipeRepositoryProvider)
        .swipe(uid: uid, targetUid: target, direction: direction)
        .ignore();

    if (state.cards.length - _swipedInDeck <= prefetchThreshold) _prefetch();
    return true;
  }

  Future<void> _prefetch() async {
    if (_prefetching || _nextBatch != null) return;
    _prefetching = true;
    try {
      if (_pool.isEmpty) await _refillPool();
      // Cards still on screen come back from a refill; they are not new.
      final onScreen = {for (final card in state.cards) card.user.id};
      _pool.removeWhere((candidate) => onScreen.contains(candidate.user.id));
      _nextBatch = _takeBatch();
    } on Exception {
      _nextBatch = null;
    } finally {
      _prefetching = false;
    }
  }

  /// Called when the last card of the deck has been swiped.
  Future<void> onDeckFinished() async {
    final ready = _nextBatch;
    _nextBatch = null;
    if (ready != null && ready.isNotEmpty) {
      _deal(ready);
      return;
    }
    await reload();
  }
}

final discoverControllerProvider = NotifierProvider<DiscoverController, DiscoverState>(
  DiscoverController.new,
);

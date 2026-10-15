import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/strings.dart';
import '../application/discover_controller.dart';

/// Swipeable stack of nearby people with pass, super like and like buttons.
class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _swiper = CardSwiperController();

  @override
  void dispose() {
    _swiper.dispose();
    super.dispose();
  }

  static SwipeDirection? _directionFor(CardSwiperDirection direction) => switch (direction) {
    CardSwiperDirection.right => SwipeDirection.like,
    CardSwiperDirection.left => SwipeDirection.pass,
    CardSwiperDirection.top => SwipeDirection.superlike,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(discoverControllerProvider);
    final controller = ref.read(discoverControllerProvider.notifier);

    ref.listen(discoverControllerProvider.select((s) => s.likeLimitHit), (previous, next) {
      if (next == previous) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(Strings.likeLimitReached)));
    });

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: Strings.accountSettingsTitle,
          onPressed: () => context.push(Routes.accountSettings),
        ),
        title: const PairUpLogo(size: 30, showWordmark: true),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: Strings.discoverySettingsTitle,
            onPressed: () => context.push(Routes.discoverySettings),
          ),
        ],
      ),
      body: switch (state.status) {
        DiscoverStatus.loading => const LoadingView(message: Strings.discoverLoading),
        DiscoverStatus.error => ErrorView(
          message: Strings.discoverError,
          retryLabel: Strings.tryAgain,
          onRetry: controller.reload,
        ),
        DiscoverStatus.empty => Column(
          children: [
            Expanded(
              child: EmptyView(
                title: Strings.discoverEmptyTitle,
                message: Strings.discoverEmptyMessage,
                icon: Icons.travel_explore_rounded,
                actionLabel: Strings.discoverEmptyAction,
                onAction: () => context.push(Routes.discoverySettings),
              ),
            ),
            // New people may have joined since the last search.
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: TextButton.icon(
                onPressed: controller.reload,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text(Strings.discoverCheckAgain),
              ),
            ),
          ],
        ),
        DiscoverStatus.ready => Column(
          children: [
            Expanded(
              child: CardSwiper(
                // A new deck starts again from its first card.
                key: ValueKey(state.deckId),
                controller: _swiper,
                cardsCount: state.cards.length,
                numberOfCardsDisplayed: state.cards.length < 2 ? state.cards.length : 2,
                isLoop: false,
                // Cards move only with the Pass, Super like and Like buttons; dragging
                // a card does nothing. Button swipes go through the controller, which
                // this flag does not block. Taps on the card still change photos.
                isDisabled: true,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                backCardOffset: const Offset(0, 24),
                allowedSwipeDirection: const AllowedSwipeDirection.only(
                  left: true,
                  right: true,
                  up: true,
                ),
                onSwipe: (previousIndex, _, direction) {
                  final swipe = _directionFor(direction);
                  final accepted = swipe != null && controller.swipe(previousIndex, swipe);
                  // A light tap confirms the swipe; a refused like gives none.
                  if (accepted) HapticFeedback.lightImpact();
                  return accepted;
                },
                onEnd: controller.onDeckFinished,
                cardBuilder: (context, index, _, _) {
                  final card = state.cards[index];
                  return ProfileCard(
                    user: card.user,
                    distanceLabel: Strings.kmAway(card.distanceKm),
                    onInfoTap: () => context.push(Routes.userDetail(card.user.id)),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RoundButton(
                    icon: Icons.close_rounded,
                    color: PairUpColors.muted,
                    tooltip: Strings.pass,
                    onTap: () => _swiper.swipe(CardSwiperDirection.left),
                  ),
                  const SizedBox(width: 20),
                  _RoundButton(
                    icon: Icons.star_rounded,
                    color: PairUpColors.superLike,
                    tooltip: Strings.superLike,
                    size: 52,
                    onTap: () => _swiper.swipe(CardSwiperDirection.top),
                  ),
                  const SizedBox(width: 20),
                  _RoundButton(
                    icon: Icons.favorite_rounded,
                    color: PairUpColors.onBrand,
                    tooltip: Strings.like,
                    gradient: true,
                    onTap: () => _swiper.swipe(CardSwiperDirection.right),
                  ),
                ],
              ),
            ),
          ],
        ),
      },
    );
  }
}

/// Circular action button under the card stack.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
    this.size = 62,
    this.gradient = false,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;
  final double size;

  /// Fill with the brand gradient (the like button); otherwise white with a border.
  final bool gradient;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: gradient ? null : PairUpColors.surface,
            gradient: gradient ? PairUpColors.brandGradient : null,
            border: gradient ? null : Border.all(color: PairUpColors.line),
          ),
          child: InkWell(
            onTap: onTap,
            child: Icon(icon, color: color, size: size * 0.46),
          ),
        ),
      ),
    );
  }
}

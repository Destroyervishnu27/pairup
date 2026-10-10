import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/strings.dart';
import '../application/matches_providers.dart';

/// "It's a Match!" celebration: both photos, then message or keep swiping.
class MatchScreen extends ConsumerWidget {
  const MatchScreen({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider);
    final match = ref.watch(matchProvider(matchId)).value;
    final me = ref.watch(currentUserProfileProvider).value;
    final otherUid = uid == null ? null : match?.otherUid(uid);
    final other = otherUid == null || otherUid.isEmpty
        ? null
        : ref.watch(userProfileProvider(otherUid)).value;

    void close() => context.canPop() ? context.pop() : context.go(Routes.discover);

    // The screen is dark, so the status bar needs light icons.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: PairUpColors.ink,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              children: [
                const Spacer(flex: 2),
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => PairUpColors.brandGradient.createShader(bounds),
                  child: Text(
                    Strings.matchTitle,
                    textAlign: TextAlign.center,
                    style: PairUpTextStyles.heading.copyWith(
                      fontSize: 40,
                      fontStyle: FontStyle.italic,
                      color: PairUpColors.onBrand,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  other == null ? Strings.matchSubtitleGeneric : Strings.matchSubtitle(other.name),
                  textAlign: TextAlign.center,
                  style: PairUpTextStyles.body.copyWith(
                    color: PairUpColors.onBrand.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 48),
                // The photos pop in, slightly overshooting, as the screen opens.
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.6, end: 1),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.elasticOut,
                  builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                  child: _MatchedAvatars(me: me, other: other),
                ),
                const Spacer(flex: 3),
                PairUpGradientButton(
                  label: Strings.sendMessage,
                  onPressed: () => context.pushReplacement(Routes.chat(matchId)),
                ),
                const SizedBox(height: 12),
                PairUpOutlineButton(
                  label: Strings.keepSwiping,
                  foregroundColor: PairUpColors.onBrand,
                  backgroundColor: Colors.transparent,
                  borderColor: PairUpColors.onBrand.withValues(alpha: 0.4),
                  onPressed: close,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The two profile photos overlapping, with a heart badge where they meet.
class _MatchedAvatars extends StatelessWidget {
  const _MatchedAvatars({required this.me, required this.other});

  final AppUser? me;
  final AppUser? other;

  static const _size = 132.0;
  static const _overlap = 28.0;

  @override
  Widget build(BuildContext context) {
    Widget avatar(AppUser? user) => Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(color: PairUpColors.onBrand, shape: BoxShape.circle),
      child: PairUpAvatar(imageUrl: user?.primaryPhoto, name: user?.name, size: _size),
    );

    const width = (_size + 8) * 2 - _overlap;
    return SizedBox(
      width: width,
      height: _size + 8 + 22,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(left: 0, top: 0, child: avatar(me)),
          Positioned(right: 0, top: 0, child: avatar(other)),
          Positioned(
            bottom: 0,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: PairUpColors.brandGradient,
                shape: BoxShape.circle,
                border: Border.all(color: PairUpColors.onBrand, width: 3),
              ),
              child: const Icon(Icons.favorite_rounded, color: PairUpColors.onBrand, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

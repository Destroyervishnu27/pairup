import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/strings.dart';
import '../application/profile_completion.dart';

/// The user's own profile: photo with a completion ring, photos, interests
/// and the way into Edit profile and settings.
class MyProfileScreen extends ConsumerWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(Strings.profileTitle, style: PairUpTextStyles.heading),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: Strings.accountSettingsTitle,
            onPressed: () => context.push(Routes.accountSettings),
          ),
        ],
      ),
      body: profile.when(
        loading: () => const LoadingView(),
        error: (_, _) => ErrorView(
          message: Strings.profileLoadError,
          retryLabel: Strings.tryAgain,
          onRetry: () => ref.invalidate(currentUserProfileProvider),
        ),
        data: (user) {
          if (user == null) return const ErrorView(message: Strings.profileLoadError);

          final completion = profileCompletion(user);
          final subtitle = [
            if ((user.job ?? '').isNotEmpty) user.job!,
            if ((user.city ?? '').isNotEmpty) user.city!,
          ].join(' · ');

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Center(child: _CompletionAvatar(user: user, percent: completion)),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      '${user.name}, ${user.age}',
                      style: PairUpTextStyles.title.copyWith(fontSize: 22),
                    ),
                  ),
                  if (user.isVerified) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.verified_rounded, size: 20, color: PairUpColors.secondary),
                  ],
                ],
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(subtitle, textAlign: TextAlign.center, style: PairUpTextStyles.bodyMuted),
              ],
              if (!user.isActive) ...[
                const SizedBox(height: 12),
                const Center(child: PairUpChip(label: Strings.accountPaused, icon: Icons.pause)),
              ],
              const SizedBox(height: 22),
              _PhotoRow(photos: user.photos, onAdd: () => context.push(Routes.editProfile)),
              if (user.bio.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text(Strings.aboutSection.toUpperCase(), style: PairUpTextStyles.overline),
                const SizedBox(height: 8),
                Text(user.bio, style: PairUpTextStyles.body),
              ],
              const SizedBox(height: 22),
              Text(Strings.interestsLabel.toUpperCase(), style: PairUpTextStyles.overline),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final interest in user.interests) PairUpChip(label: interest)],
              ),
              const SizedBox(height: 28),
              PairUpGradientButton(
                label: Strings.editProfile,
                onPressed: () => context.push(Routes.editProfile),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Avatar inside a pink ring that fills with the profile completion.
class _CompletionAvatar extends StatelessWidget {
  const _CompletionAvatar({required this.user, required this.percent});

  final AppUser user;
  final int percent;

  static const _size = 112.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size + 16,
      height: _size + 28,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          CustomPaint(
            size: const Size.square(_size + 16),
            painter: _RingPainter(progress: percent / 100),
          ),
          Positioned(
            top: 8,
            child: PairUpAvatar(imageUrl: user.primaryPhoto, name: user.name, size: _size),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: PairUpColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: PairUpColors.tint),
              ),
              child: Text(
                Strings.percentComplete(percent),
                style: PairUpTextStyles.caption.copyWith(
                  color: PairUpColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress});

  final double progress;

  static const _stroke = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..color = PairUpColors.tint;
    final fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..color = PairUpColors.primary;

    canvas
      ..drawArc(rect, 0, math.pi * 2, false, track)
      // Starts at the top and runs clockwise.
      ..drawArc(rect, -math.pi / 2, math.pi * 2 * progress.clamp(0, 1), false, fill);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => oldDelegate.progress != progress;
}

/// The first photos in a row, ending with a dashed tile that opens Edit profile.
class _PhotoRow extends StatelessWidget {
  const _PhotoRow({required this.photos, required this.onAdd});

  final List<String> photos;
  final VoidCallback onAdd;

  static const _visible = 2;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Row(
      children: [
        for (final url in photos.take(_visible)) ...[
          Expanded(
            child: AspectRatio(
              aspectRatio: 4 / 5,
              child: ClipRRect(
                borderRadius: radius,
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => const ColoredBox(color: PairUpColors.tint),
                  errorWidget: (_, _, _) => const ColoredBox(color: PairUpColors.tint),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: Material(
              color: PairUpColors.tint.withValues(alpha: 0.4),
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: const BorderSide(color: PairUpColors.primary),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onAdd,
                child: Center(
                  child: photos.length > _visible
                      ? Text(
                          '+${photos.length - _visible}',
                          style: PairUpTextStyles.title.copyWith(color: PairUpColors.primary),
                        )
                      : const Icon(
                          Icons.add_rounded,
                          size: 28,
                          color: PairUpColors.primary,
                          semanticLabel: Strings.addPhoto,
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

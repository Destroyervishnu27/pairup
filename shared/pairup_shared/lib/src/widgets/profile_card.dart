import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';
import 'pairup_chip.dart';

/// Swipeable Discover card: full-bleed photo with indicator bars, a dark fade
/// and the person's name, age, job, distance and first interests.
///
/// Tapping the left or right half of the photo changes the photo; tapping the
/// text at the bottom calls [onInfoTap].
class ProfileCard extends StatefulWidget {
  const ProfileCard({
    super.key,
    required this.user,
    this.distanceLabel,
    this.onInfoTap,
    this.borderRadius = 22,
  });

  final AppUser user;

  /// Rounded distance, e.g. "3 km away"; never an exact location.
  final String? distanceLabel;
  final VoidCallback? onInfoTap;
  final double borderRadius;

  /// Interests shown on the card; the full list is on the profile detail screen.
  static const maxChips = 3;

  @override
  State<ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends State<ProfileCard> {
  int _photoIndex = 0;

  @override
  void didUpdateWidget(ProfileCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.id != widget.user.id) _photoIndex = 0;
  }

  void _showPhoto(int delta) {
    final count = widget.user.photos.length;
    if (count < 2) return;
    setState(() => _photoIndex = (_photoIndex + delta).clamp(0, count - 1));
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final photos = user.photos;
    final subtitle = [
      if (user.job != null && user.job!.isNotEmpty) user.job!,
      ?widget.distanceLabel,
    ].join(' · ');

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (photos.isEmpty)
            const DecoratedBox(decoration: BoxDecoration(gradient: PairUpColors.brandGradient))
          else
            CachedNetworkImage(
              imageUrl: photos[_photoIndex.clamp(0, photos.length - 1)],
              fit: BoxFit.cover,
              placeholder: (_, _) => const ColoredBox(color: PairUpColors.tint),
              errorWidget: (_, _, _) => const DecoratedBox(
                decoration: BoxDecoration(gradient: PairUpColors.brandGradient),
              ),
            ),
          // Left and right halves page through the photos.
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showPhoto(-1),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showPhoto(1),
                ),
              ),
            ],
          ),
          if (photos.length > 1)
            Positioned(
              top: 10,
              left: 12,
              right: 12,
              child: _PhotoIndicator(count: photos.length, index: _photoIndex),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onInfoTap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      PairUpColors.ink.withValues(alpha: 0),
                      PairUpColors.ink.withValues(alpha: 0.85),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 56, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${user.name}, ${user.age}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PairUpTextStyles.heading.copyWith(
                                color: PairUpColors.onBrand,
                                fontSize: 24,
                              ),
                            ),
                          ),
                          if (user.isVerified) ...[
                            const SizedBox(width: 8),
                            const Icon(Icons.verified_rounded, size: 22, color: PairUpColors.onBrand),
                          ],
                        ],
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PairUpTextStyles.body.copyWith(
                            color: PairUpColors.onBrand.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                      if (user.interests.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final interest in user.interests.take(ProfileCard.maxChips))
                              PairUpChip(
                                label: interest,
                                backgroundColor: PairUpColors.onBrand.withValues(alpha: 0.22),
                                foregroundColor: PairUpColors.onBrand,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Row of thin bars, one per photo, with the current one highlighted.
class _PhotoIndicator extends StatelessWidget {
  const _PhotoIndicator({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: PairUpColors.onBrand.withValues(alpha: i == index ? 1 : 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

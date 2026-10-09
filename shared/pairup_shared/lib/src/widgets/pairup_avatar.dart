import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';

/// Round profile photo. Falls back to the first letter of [name] on the brand
/// gradient when there is no photo or it fails to load.
class PairUpAvatar extends StatelessWidget {
  const PairUpAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = 48,
    this.showRing = false,
    this.ringColor = PairUpColors.primary,
  });

  final String? imageUrl;
  final String? name;

  /// Diameter of the photo, not counting the ring.
  final double size;

  /// Draws a coloured ring around the photo (unopened matches).
  final bool showRing;
  final Color ringColor;

  String get _initial {
    final trimmed = name?.trim() ?? '';
    return trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final fallback = DecoratedBox(
      decoration: const BoxDecoration(gradient: PairUpColors.brandGradient),
      child: Center(
        child: Text(
          _initial,
          style: PairUpTextStyles.title.copyWith(
            color: PairUpColors.onBrand,
            fontSize: size * 0.4,
          ),
        ),
      ),
    );

    final url = imageUrl;
    final photo = ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: url == null || url.isEmpty
            ? fallback
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, _) => const ColoredBox(color: PairUpColors.tint),
                errorWidget: (_, _, _) => fallback,
              ),
      ),
    );

    if (!showRing) return photo;

    final ringWidth = (size * 0.045).clamp(2.0, 4.0);
    return Container(
      padding: EdgeInsets.all(ringWidth),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: ringWidth),
      ),
      child: photo,
    );
  }
}

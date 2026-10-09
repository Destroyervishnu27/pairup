import 'package:flutter/material.dart';

/// PairUp brand palette. Apps never hard-code a hex value; they read it from here.
abstract final class PairUpColors {
  /// Pair Pink — like button, active tab, links, badges.
  static const primary = Color(0xFFFF3D6E);

  /// Up Violet — gradient end, read receipts, admin accents.
  static const secondary = Color(0xFF7B3FE4);

  /// Headings, body text, admin sidebar, match screen.
  static const ink = Color(0xFF1E1B2E);

  /// Secondary text, inactive icons.
  static const muted = Color(0xFF6E6A7C);

  /// Screen background.
  static const background = Color(0xFFFFF7FA);

  /// Cards, sheets, nav bar.
  static const surface = Color(0xFFFFFFFF);

  /// Borders, dividers.
  static const line = Color(0xFFF1E6EC);

  /// Chips, soft badges.
  static const tint = Color(0xFFFFE4EC);

  /// Super like star, warnings.
  static const superLike = Color(0xFFFFB020);

  /// Online dot, positive stats.
  static const success = Color(0xFF22C55E);

  /// Ban, errors, open reports.
  static const error = Color(0xFFE5484D);

  /// Text and icons on top of [primary], [secondary] or [brandGradient].
  static const onBrand = Color(0xFFFFFFFF);

  /// Logo, primary buttons, sent chat bubbles, splash.
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );
}

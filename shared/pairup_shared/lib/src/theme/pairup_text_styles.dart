import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'pairup_colors.dart';

/// Named Poppins text styles used across the PairUp apps.
abstract final class PairUpTextStyles {
  /// Base Poppins text theme in ink, used by `PairUpTheme`.
  ///
  /// Built style by style so each one loads the Poppins file for its own weight.
  static TextTheme get textTheme {
    final base = Typography.englishLike2021.merge(Typography.blackMountainView);
    TextStyle? poppins(TextStyle? style) =>
        style == null ? null : GoogleFonts.poppins(textStyle: style);

    return TextTheme(
      displayLarge: poppins(base.displayLarge),
      displayMedium: poppins(base.displayMedium),
      displaySmall: poppins(base.displaySmall),
      headlineLarge: poppins(base.headlineLarge),
      headlineMedium: poppins(base.headlineMedium),
      headlineSmall: poppins(base.headlineSmall),
      titleLarge: poppins(base.titleLarge),
      titleMedium: poppins(base.titleMedium),
      titleSmall: poppins(base.titleSmall),
      bodyLarge: poppins(base.bodyLarge),
      bodyMedium: poppins(base.bodyMedium),
      bodySmall: poppins(base.bodySmall),
      labelLarge: poppins(base.labelLarge),
      labelMedium: poppins(base.labelMedium),
      labelSmall: poppins(base.labelSmall),
    ).apply(bodyColor: PairUpColors.ink, displayColor: PairUpColors.ink);
  }

  /// Screen titles, e.g. "Matches".
  static TextStyle get heading =>
      GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w700, color: PairUpColors.ink);

  /// Section and card titles.
  static TextStyle get title =>
      GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: PairUpColors.ink);

  /// Default body text.
  static TextStyle get body =>
      GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w400, color: PairUpColors.ink);

  /// Secondary text under titles.
  static TextStyle get bodyMuted => body.copyWith(color: PairUpColors.muted);

  /// Button labels.
  static TextStyle get button => GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600);

  /// Small uppercase section labels, e.g. "NEW MATCHES".
  static TextStyle get overline => GoogleFonts.poppins(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: PairUpColors.muted,
  );

  /// Timestamps and helper text.
  static TextStyle get caption =>
      GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w400, color: PairUpColors.muted);

  /// Logo wordmark.
  static TextStyle get wordmark => GoogleFonts.poppins(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: PairUpColors.ink,
  );
}

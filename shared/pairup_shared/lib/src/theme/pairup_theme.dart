import 'package:flutter/material.dart';

import 'pairup_colors.dart';
import 'pairup_text_styles.dart';

/// Builds the Material 3 theme shared by the user app, admin mobile and admin web.
abstract final class PairUpTheme {
  /// Pill buttons.
  static const buttonRadius = 24.0;
  static const buttonHeight = 48.0;

  static const cardRadius = 18.0;
  static const inputRadius = 14.0;
  static const chipRadius = 12.0;
  static const sheetRadius = 28.0;

  static const _colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: PairUpColors.primary,
    onPrimary: PairUpColors.onBrand,
    primaryContainer: PairUpColors.tint,
    onPrimaryContainer: PairUpColors.primary,
    secondary: PairUpColors.secondary,
    onSecondary: PairUpColors.onBrand,
    secondaryContainer: PairUpColors.tint,
    onSecondaryContainer: PairUpColors.secondary,
    error: PairUpColors.error,
    onError: PairUpColors.onBrand,
    surface: PairUpColors.surface,
    onSurface: PairUpColors.ink,
    onSurfaceVariant: PairUpColors.muted,
    outline: PairUpColors.line,
    outlineVariant: PairUpColors.line,
    surfaceTint: Colors.transparent,
  );

  static ThemeData light() {
    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(buttonRadius));
    const buttonSize = Size(64, buttonHeight);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 24);

    OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(inputRadius),
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme,
      scaffoldBackgroundColor: PairUpColors.background,
      textTheme: PairUpTextStyles.textTheme,
      dividerTheme: const DividerThemeData(color: PairUpColors.line, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: PairUpColors.background,
        foregroundColor: PairUpColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: PairUpTextStyles.title,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: PairUpTextStyles.button,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: PairUpColors.primary,
          foregroundColor: PairUpColors.onBrand,
          elevation: 0,
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: PairUpTextStyles.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: PairUpColors.ink,
          backgroundColor: PairUpColors.surface,
          side: const BorderSide(color: PairUpColors.line),
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: PairUpTextStyles.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: PairUpColors.primary,
          shape: buttonShape,
          textStyle: PairUpTextStyles.button,
        ),
      ),
      cardTheme: CardThemeData(
        color: PairUpColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: PairUpColors.line),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: PairUpColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: PairUpTextStyles.bodyMuted,
        border: inputBorder(PairUpColors.line),
        enabledBorder: inputBorder(PairUpColors.line),
        focusedBorder: inputBorder(PairUpColors.primary, 1.5),
        errorBorder: inputBorder(PairUpColors.error),
        focusedErrorBorder: inputBorder(PairUpColors.error, 1.5),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: PairUpColors.tint,
        selectedColor: PairUpColors.primary,
        side: BorderSide.none,
        labelStyle: PairUpTextStyles.caption.copyWith(
          color: PairUpColors.primary,
          fontWeight: FontWeight.w500,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(chipRadius)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: PairUpColors.surface,
        selectedItemColor: PairUpColors.primary,
        unselectedItemColor: PairUpColors.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: PairUpTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: PairUpTextStyles.caption,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: PairUpColors.surface,
        indicatorColor: PairUpColors.tint,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? PairUpColors.primary
                : PairUpColors.muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? PairUpTextStyles.caption.copyWith(
                  color: PairUpColors.primary,
                  fontWeight: FontWeight.w600,
                )
              : PairUpTextStyles.caption,
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: PairUpColors.primary,
        inactiveTrackColor: PairUpColors.tint,
        thumbColor: PairUpColors.primary,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: PairUpColors.primary,
        linearTrackColor: PairUpColors.tint,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: PairUpColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(sheetRadius)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PairUpColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: PairUpColors.ink,
        contentTextStyle: PairUpTextStyles.body.copyWith(color: PairUpColors.onBrand),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(inputRadius)),
      ),
    );
  }
}

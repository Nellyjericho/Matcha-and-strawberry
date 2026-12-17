import 'package:flutter/material.dart';
import 'package:matcha_and_strawberry/core/theme/app_colors.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_typography.dart';

/// Builds the Material [ThemeData] configured for Matcha & Strawberry.
abstract final class AppTheme {
  /// Standard pixel-inspired corner radius (subtle, crisp rather than bubbly).
  static const double pixelRadius = 4.0;

  /// Standard pixel-art border stroke width.
  static const double borderWidth = 2.0;

  static ThemeData light() {
    final textTheme = AppTypography.buildTextTheme();

    const colorScheme = ColorScheme.light(
      primary: AppColors.pressedBerry,
      onPrimary: AppColors.washiCream,
      primaryContainer: AppColors.strawberryMilk,
      onPrimaryContainer: AppColors.deepMatchaInk,
      secondary: AppColors.matchaSage,
      onSecondary: AppColors.deepMatchaInk,
      secondaryContainer: AppColors.matchaCream,
      onSecondaryContainer: AppColors.deepMatchaInk,
      surface: AppColors.washiCream,
      onSurface: AppColors.deepMatchaInk,
      surfaceContainerHighest: AppColors.cloudMist,
      outline: AppColors.deepMatchaInk,
      error: AppColors.pressedBerry,
      onError: AppColors.washiCream,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(pixelRadius),
      borderSide: const BorderSide(
        color: AppColors.deepMatchaInk,
        width: borderWidth,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.washiCream,
      textTheme: textTheme,
      extensions: const <ThemeExtension<dynamic>>[AppPalette.light],
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.washiCream,
        foregroundColor: AppColors.deepMatchaInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
        shape: const Border(
          bottom: BorderSide(
            color: AppColors.deepMatchaInk,
            width: borderWidth,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.deepMatchaInk,
        thickness: 1.5,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cloudMist,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.deepMatchaInk.withValues(alpha: 0.55),
        ),
        labelStyle: textTheme.labelLarge,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(pixelRadius),
          borderSide: const BorderSide(
            color: AppColors.pressedBerry,
            width: 2.5,
          ),
        ),
      ),
    );
  }
}

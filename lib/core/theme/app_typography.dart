import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:matcha_and_strawberry/core/theme/app_colors.dart';

/// Hybrid typography pairing crisp pixel headings with readable rounded body copy.
///
/// Keeping pixel fonts strictly on titles, badges, and timers preserves the
/// retro handheld charm without fatiguing the eyes on schedules or notes.
abstract final class AppTypography {
  /// Builds the app's unified [TextTheme] colored in [AppColors.deepMatchaInk].
  static TextTheme buildTextTheme() {
    final baseBody = GoogleFonts.nunitoTextTheme();

    TextStyle pixelStyle({
      required double fontSize,
      FontWeight fontWeight = FontWeight.w400,
      double height = 1.25,
      double letterSpacing = 0.2,
    }) {
      return GoogleFonts.silkscreen(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        color: AppColors.deepMatchaInk,
      );
    }

    TextStyle bodyStyle({
      required double fontSize,
      FontWeight fontWeight = FontWeight.w600,
      double height = 1.4,
    }) {
      return GoogleFonts.nunito(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        color: AppColors.deepMatchaInk,
      );
    }

    return baseBody.copyWith(
      headlineLarge: pixelStyle(fontSize: 22, fontWeight: FontWeight.w700),
      headlineMedium: pixelStyle(fontSize: 18, fontWeight: FontWeight.w700),
      headlineSmall: pixelStyle(fontSize: 15, fontWeight: FontWeight.w700),
      titleLarge: pixelStyle(fontSize: 14, fontWeight: FontWeight.w700),
      titleMedium: bodyStyle(fontSize: 16, fontWeight: FontWeight.w700),
      titleSmall: bodyStyle(fontSize: 14, fontWeight: FontWeight.w700),
      bodyLarge: bodyStyle(fontSize: 15, fontWeight: FontWeight.w600),
      bodyMedium: bodyStyle(fontSize: 14, fontWeight: FontWeight.w600),
      bodySmall: bodyStyle(fontSize: 12, fontWeight: FontWeight.w600),
      labelLarge: pixelStyle(fontSize: 12, fontWeight: FontWeight.w700),
      labelMedium: pixelStyle(fontSize: 10, fontWeight: FontWeight.w400),
      labelSmall: bodyStyle(fontSize: 11, fontWeight: FontWeight.w700),
    );
  }

  /// Helper style for aligned timestamps like `09:30 - 10:15`.
  static TextStyle tabularTime({double fontSize = 13}) {
    return GoogleFonts.nunito(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: AppColors.deepMatchaInk,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

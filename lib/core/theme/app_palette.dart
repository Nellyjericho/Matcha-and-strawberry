import 'package:flutter/material.dart';
import 'package:matcha_and_strawberry/core/theme/app_colors.dart';

/// Semantic color tokens exposed via Flutter's [ThemeExtension] API.
///
/// Using a [ThemeExtension] instead of raw static colors everywhere lets widgets
/// query `context.palette.paperBackground` cleanly and keeps future theme
/// variations (such as an evening/dim stationery mode) straightforward.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.paperBackground,
    required this.surfaceMist,
    required this.cardMatcha,
    required this.accentSage,
    required this.ink,
    required this.accentStrawberry,
    required this.primaryBerry,
  });

  /// Primary warm paper background (`#ECE3D2`).
  final Color paperBackground;

  /// Secondary neutral surface for inputs and sheets (`#ECEBF1`).
  final Color surfaceMist;

  /// Soft matcha card and time-block surface (`#D7DAB3`).
  final Color cardMatcha;

  /// Secondary matcha accent for wellness progress and calm buttons (`#9FAA74`).
  final Color accentSage;

  /// Primary fountain-pen ink, borders, and pixel shadows (`#4A6644`).
  final Color ink;

  /// Soft strawberry surface for badges and cozy highlights (`#F4C7D0`).
  final Color accentStrawberry;

  /// High-emphasis rose accent for primary actions (`#C66F80`).
  final Color primaryBerry;

  /// Default cozy daytime stationery palette.
  static const AppPalette light = AppPalette(
    paperBackground: AppColors.washiCream,
    surfaceMist: AppColors.cloudMist,
    cardMatcha: AppColors.matchaCream,
    accentSage: AppColors.matchaSage,
    ink: AppColors.deepMatchaInk,
    accentStrawberry: AppColors.strawberryMilk,
    primaryBerry: AppColors.pressedBerry,
  );

  @override
  AppPalette copyWith({
    Color? paperBackground,
    Color? surfaceMist,
    Color? cardMatcha,
    Color? accentSage,
    Color? ink,
    Color? accentStrawberry,
    Color? primaryBerry,
  }) {
    return AppPalette(
      paperBackground: paperBackground ?? this.paperBackground,
      surfaceMist: surfaceMist ?? this.surfaceMist,
      cardMatcha: cardMatcha ?? this.cardMatcha,
      accentSage: accentSage ?? this.accentSage,
      ink: ink ?? this.ink,
      accentStrawberry: accentStrawberry ?? this.accentStrawberry,
      primaryBerry: primaryBerry ?? this.primaryBerry,
    );
  }

  @override
  AppPalette lerp(covariant ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      paperBackground: Color.lerp(paperBackground, other.paperBackground, t)!,
      surfaceMist: Color.lerp(surfaceMist, other.surfaceMist, t)!,
      cardMatcha: Color.lerp(cardMatcha, other.cardMatcha, t)!,
      accentSage: Color.lerp(accentSage, other.accentSage, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      accentStrawberry: Color.lerp(
        accentStrawberry,
        other.accentStrawberry,
        t,
      )!,
      primaryBerry: Color.lerp(primaryBerry, other.primaryBerry, t)!,
    );
  }
}

/// Convenience getter so widgets can write `context.palette.ink`.
extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

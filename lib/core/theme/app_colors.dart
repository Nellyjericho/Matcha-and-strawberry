import 'package:flutter/material.dart';

/// The canonical color palette for **Matcha & Strawberry**.
///
/// All UI colors derive from these seven tokens to preserve a cohesive
/// Japanese stationery and cozy pixel-art aesthetic.
abstract final class AppColors {
  /// `#C66F80` — Pressed Berry Rose.
  /// Used for primary calls-to-action, active navigation indicators, and priority accents.
  static const Color pressedBerry = Color(0xFFC66F80);

  /// `#F4C7D0` — Strawberry Milk Pink.
  /// Used for soft highlight cards, mood stickers, and strawberry companion accents.
  static const Color strawberryMilk = Color(0xFFF4C7D0);

  /// `#ECEBF1` — Cloud Mist Lavender-Grey.
  /// Used for secondary surfaces, text inputs, and calm modal backgrounds.
  static const Color cloudMist = Color(0xFFECEBF1);

  /// `#4A6644` — Deep Matcha Ink.
  /// Used for primary typography, pixel-art borders, icons, and hard-offset shadows.
  static const Color deepMatchaInk = Color(0xFF4A6644);

  /// `#9FAA74` — Soft Matcha Sage.
  /// Used for secondary actions, wellness progress fills, and habit completion states.
  static const Color matchaSage = Color(0xFF9FAA74);

  /// `#D7DAB3` — Steamed Matcha Cream.
  /// Used for subtle card fills, calendar time-blocks, and gentle surface contrast.
  static const Color matchaCream = Color(0xFFD7DAB3);

  /// `#ECE3D2` — Warm Washi Cream.
  /// Used as the primary dot-grid notebook canvas background.
  static const Color washiCream = Color(0xFFECE3D2);
}

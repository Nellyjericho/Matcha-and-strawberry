import 'package:flutter/material.dart';
import 'package:matcha_and_strawberry/core/theme/app_colors.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_theme.dart';

/// The two companion mascots of Matcha & Strawberry.
enum MascotKind {
  matcha(displayName: 'Matcha', tagline: 'Calm Focus & Gentle Pacing'),
  strawberry(displayName: 'Strawberry', tagline: 'Warm Energy & Self-Care');

  const MascotKind({required this.displayName, required this.tagline});

  final String displayName;
  final String tagline;
}

/// Displays either a future exported pixel PNG sprite or a crisp built-in
/// pixel-grid placeholder painted from the app palette.
class MascotAvatar extends StatelessWidget {
  const MascotAvatar({
    super.key,
    required this.kind,
    this.size = 56,
    this.assetPath,
    this.showFrame = true,
  });

  final MascotKind kind;
  final double size;

  /// Optional path to a custom pixel-art PNG asset (e.g. exported from `.pxo`).
  /// Rendered with [FilterQuality.none] so pixels stay razor-sharp.
  final String? assetPath;

  final bool showFrame;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final frameBg = kind == MascotKind.matcha
        ? palette.cardMatcha
        : palette.accentStrawberry;

    final sprite = assetPath != null
        ? Image.asset(
            assetPath!,
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
          )
        : CustomPaint(
            size: Size.square(size),
            painter: _PlaceholderSpritePainter(kind: kind),
          );

    if (!showFrame) {
      return sprite;
    }

    return Container(
      width: size + 12,
      height: size + 12,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: frameBg,
        borderRadius: BorderRadius.circular(AppTheme.pixelRadius),
        border: Border.all(color: palette.ink, width: AppTheme.borderWidth),
      ),
      child: sprite,
    );
  }
}

class _PlaceholderSpritePainter extends CustomPainter {
  const _PlaceholderSpritePainter({required this.kind});

  final MascotKind kind;

  static const List<String> _matchaGrid = [
    '....W..W....',
    '...W..W.....',
    '............',
    '..IIIIIII...',
    '.IMMMMMMMI..',
    '.ICCCCCCCII.',
    '.ICICCCIC.II',
    '.IBCCCCCB.II',
    '.ICCCCCCCII.',
    '..ICCCCCCI..',
    '...IIIIII...',
    '............',
  ];

  static const List<String> _strawberryGrid = [
    '.....II.....',
    '...IIGGII...',
    '..IGGGGGGI..',
    '..ISSSSSSI..',
    '.ISWSSSSWSI.',
    '.ISSSSSSSSI.',
    '.ISISSSISSI.',
    '.ISPSSSSPSI.',
    '..ISSSSSSI..',
    '...ISSSSI...',
    '....IIII....',
    '............',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final grid = kind == MascotKind.matcha ? _matchaGrid : _strawberryGrid;
    final cellW = size.width / 12;
    final cellH = size.height / 12;
    final paint = Paint();

    for (var row = 0; row < grid.length; row++) {
      final line = grid[row];
      for (var col = 0; col < line.length; col++) {
        final color = _colorForCode(line[col]);
        if (color == null) continue;
        paint.color = color;
        canvas.drawRect(
          Rect.fromLTWH(col * cellW, row * cellH, cellW + 0.3, cellH + 0.3),
          paint,
        );
      }
    }
  }

  Color? _colorForCode(String code) => switch (code) {
    'I' => AppColors.deepMatchaInk,
    'M' => AppColors.matchaSage,
    'G' => AppColors.matchaSage,
    'C' => AppColors.washiCream,
    'W' => AppColors.cloudMist,
    'B' => AppColors.strawberryMilk,
    'P' => AppColors.strawberryMilk,
    'S' => AppColors.pressedBerry,
    _ => null,
  };

  @override
  bool shouldRepaint(covariant _PlaceholderSpritePainter oldDelegate) {
    return oldDelegate.kind != kind;
  }
}

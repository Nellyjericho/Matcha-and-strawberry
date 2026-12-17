import 'package:flutter/material.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';

/// Paints a warm Japanese dot-grid notebook canvas beneath screen content.
class StationeryBackground extends StatelessWidget {
  const StationeryBackground({
    super.key,
    required this.child,
    this.dotSpacing = 22.0,
    this.showMarginRule = false,
  });

  final Widget child;
  final double dotSpacing;

  /// Optional subtle pink notebook margin rule on the left edge.
  final bool showMarginRule;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ColoredBox(
      color: palette.paperBackground,
      child: CustomPaint(
        painter: _DotGridPainter(
          dotColor: palette.ink.withValues(alpha: 0.16),
          marginColor: palette.accentStrawberry.withValues(alpha: 0.75),
          spacing: dotSpacing,
          showMarginRule: showMarginRule,
        ),
        child: child,
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter({
    required this.dotColor,
    required this.marginColor,
    required this.spacing,
    required this.showMarginRule,
  });

  final Color dotColor;
  final Color marginColor;
  final double spacing;
  final bool showMarginRule;

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()..color = dotColor;

    for (double y = spacing / 2; y < size.height; y += spacing) {
      for (double x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawRect(Rect.fromLTWH(x, y, 2, 2), dotPaint);
      }
    }

    if (showMarginRule) {
      final rulePaint = Paint()
        ..color = marginColor
        ..strokeWidth = 1.5;
      const double marginX = 28.0;
      canvas.drawLine(
        const Offset(marginX, 0),
        Offset(marginX, size.height),
        rulePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) {
    return oldDelegate.dotColor != dotColor ||
        oldDelegate.marginColor != marginColor ||
        oldDelegate.spacing != spacing ||
        oldDelegate.showMarginRule != showMarginRule;
  }
}

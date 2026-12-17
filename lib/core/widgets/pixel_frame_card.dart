import 'package:flutter/material.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_theme.dart';

/// A stationery card framed with a crisp pixel-art border and flat shadow.
///
/// Optionally displays a decorative "washi tape" strip across the top edge.
class PixelFrameCard extends StatelessWidget {
  const PixelFrameCard({
    super.key,
    required this.child,
    this.backgroundColor,
    this.shadowColor,
    this.padding = const EdgeInsets.all(16),
    this.shadowOffset = const Offset(3, 3),
    this.washiTapeColor,
  });

  final Widget child;
  final Color? backgroundColor;
  final Color? shadowColor;
  final EdgeInsetsGeometry padding;
  final Offset shadowOffset;

  /// When non-null, renders a small decorative washi-tape strip at the top.
  final Color? washiTapeColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fill = backgroundColor ?? palette.surfaceMist;
    final shadow = shadowColor ?? palette.ink;

    final card = Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppTheme.pixelRadius),
        border: Border.all(color: palette.ink, width: AppTheme.borderWidth),
        boxShadow: [
          BoxShadow(
            color: shadow,
            offset: shadowOffset,
            blurRadius: 0,
            spreadRadius: 0,
          ),
        ],
      ),
      padding: padding,
      child: child,
    );

    if (washiTapeColor == null) {
      return card;
    }

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Padding(padding: const EdgeInsets.only(top: 8), child: card),
        Positioned(
          top: 0,
          child: Container(
            width: 68,
            height: 16,
            decoration: BoxDecoration(
              color: washiTapeColor!.withValues(alpha: 0.92),
              border: Border.all(color: palette.ink, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

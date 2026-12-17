import 'package:flutter/material.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_theme.dart';

/// Visual emphasis variants for [PixelButton].
enum PixelButtonVariant {
  /// High-emphasis Pressed Berry (`#C66F80`) CTA.
  primary,

  /// Calm Matcha Sage (`#9FAA74`) secondary CTA.
  secondary,

  /// Soft Strawberry Milk (`#F4C7D0`) accent action.
  strawberry,

  /// Neutral Cloud Mist (`#ECEBF1`) button.
  paper,
}

/// Tactile pixel-art button that shifts into its hard shadow when pressed.
class PixelButton extends StatefulWidget {
  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PixelButtonVariant.primary,
    this.icon,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final PixelButtonVariant variant;
  final IconData? icon;
  final bool expanded;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _isPressed = false;

  static const double _shadowDepth = 3.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isEnabled = widget.onPressed != null;

    final (Color fill, Color foreground) = switch (widget.variant) {
      PixelButtonVariant.primary => (
        palette.primaryBerry,
        palette.paperBackground,
      ),
      PixelButtonVariant.secondary => (palette.accentSage, palette.ink),
      PixelButtonVariant.strawberry => (palette.accentStrawberry, palette.ink),
      PixelButtonVariant.paper => (palette.surfaceMist, palette.ink),
    };

    final effectiveFill = isEnabled ? fill : fill.withValues(alpha: 0.5);
    final effectiveForeground = isEnabled
        ? foreground
        : foreground.withValues(alpha: 0.6);
    final offset = (_isPressed && isEnabled) ? _shadowDepth : 0.0;

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: isEnabled ? (_) => setState(() => _isPressed = false) : null,
        onTapCancel: isEnabled
            ? () => setState(() => _isPressed = false)
            : null,
        onTap: widget.onPressed,
        child: Padding(
          padding: const EdgeInsets.only(
            right: _shadowDepth,
            bottom: _shadowDepth,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 65),
            transform: Matrix4.translationValues(offset, offset, 0),
            width: widget.expanded ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: effectiveFill,
              borderRadius: BorderRadius.circular(AppTheme.pixelRadius),
              border: Border.all(
                color: palette.ink,
                width: AppTheme.borderWidth,
              ),
              boxShadow: [
                if (!(_isPressed && isEnabled))
                  BoxShadow(
                    color: palette.ink,
                    offset: const Offset(_shadowDepth, _shadowDepth),
                    blurRadius: 0,
                  ),
              ],
            ),
            child: Row(
              mainAxisSize: widget.expanded
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18, color: effectiveForeground),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: effectiveForeground,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

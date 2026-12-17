import 'package:flutter/material.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/widgets/mascot_avatar.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_frame_card.dart';
import 'package:matcha_and_strawberry/core/widgets/washi_badge.dart';

/// RPG-inspired dialogue card for the AI scheduling & wellness companion.
class CompanionDialogueBox extends StatelessWidget {
  const CompanionDialogueBox({
    super.key,
    required this.mascot,
    required this.message,
    this.statusLabel,
    this.onSpeakTap,
    this.mascotAssetPath,
  });

  final MascotKind mascot;
  final String message;
  final String? statusLabel;
  final VoidCallback? onSpeakTap;
  final String? mascotAssetPath;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return PixelFrameCard(
      backgroundColor: palette.paperBackground,
      washiTapeColor: mascot == MascotKind.matcha
          ? palette.accentSage
          : palette.accentStrawberry,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MascotAvatar(kind: mascot, size: 52, assetPath: mascotAssetPath),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    WashiBadge(
                      label: mascot.displayName.toUpperCase(),
                      backgroundColor: mascot == MascotKind.matcha
                          ? palette.cardMatcha
                          : palette.accentStrawberry,
                    ),
                    if (statusLabel != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          statusLabel!,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: palette.ink.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ],
                    if (onSpeakTap != null)
                      IconButton(
                        onPressed: onSpeakTap,
                        tooltip: 'Speak aloud (TTS)',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.volume_up_rounded,
                          size: 20,
                          color: palette.ink,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(message, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

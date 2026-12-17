import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:matcha_and_strawberry/core/router/app_router.dart';
import 'package:matcha_and_strawberry/core/services/notification_service.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/widgets/mascot_avatar.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_button.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_frame_card.dart';
import 'package:matcha_and_strawberry/core/widgets/washi_badge.dart';
import 'package:matcha_and_strawberry/features/auth/presentation/auth_controller.dart';

/// User preferences, mascot switching, and session controls.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  double _ttsRate = 0.47;

  Future<void> _sendTestNotification() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final notifications = ref.read(notificationServiceProvider);
      final permissionGranted = await notifications.requestPermissions();
      if (!permissionGranted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Allow notifications in Android settings to receive reminders.',
            ),
          ),
        );
        return;
      }

      await notifications.showTestNotification();
      messenger.showSnackBar(
        const SnackBar(content: Text('Test notification sent.')),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not send a test notification: $error')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance()
        .then((preferences) {
          if (!mounted) return;
          setState(() {
            _ttsRate = preferences.getDouble('tts_rate') ?? 0.47;
          });
        })
        .catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final session = ref.watch(sessionControllerProvider).value;
    final profile = session?.profile;
    final mascot = profile?.companionMascot ?? MascotKind.matcha;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(40, 20, 20, 32),
        children: [
          PixelFrameCard(
            backgroundColor: palette.surfaceMist,
            washiTapeColor: palette.accentStrawberry,
            child: Row(
              children: [
                MascotAvatar(kind: mascot, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (profile?.displayName.isNotEmpty ?? false)
                            ? profile!.displayName
                            : 'Notebook Owner',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        session?.account?.email ?? '',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          WashiBadge(
                            label:
                                '${profile?.preferredWakeTime ?? '07:30'} - ${profile?.preferredSleepTime ?? '23:00'}',
                          ),
                          WashiBadge(
                            label:
                                profile?.energyChronotype.label.toUpperCase() ??
                                'MORNING',
                            backgroundColor: palette.accentStrawberry,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Active Companion', style: textTheme.headlineSmall),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: PixelButton(
                  label: 'Matcha',
                  variant: mascot == MascotKind.matcha
                      ? PixelButtonVariant.secondary
                      : PixelButtonVariant.paper,
                  expanded: true,
                  onPressed: () => ref
                      .read(sessionControllerProvider.notifier)
                      .switchMascot(MascotKind.matcha),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PixelButton(
                  label: 'Strawberry',
                  variant: mascot == MascotKind.strawberry
                      ? PixelButtonVariant.strawberry
                      : PixelButtonVariant.paper,
                  expanded: true,
                  onPressed: () => ref
                      .read(sessionControllerProvider.notifier)
                      .switchMascot(MascotKind.strawberry),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Voice Companion', style: textTheme.headlineSmall),
          const SizedBox(height: 10),
          PixelFrameCard(
            backgroundColor: palette.surfaceMist,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Speak assistant replies',
                        style: textTheme.titleSmall,
                      ),
                    ),
                    Switch(
                      value: profile?.ttsEnabled ?? true,
                      onChanged: (enabled) async {
                        final preferences =
                            await SharedPreferences.getInstance();
                        await preferences.setBool('tts_enabled', enabled);
                        await ref
                            .read(sessionControllerProvider.notifier)
                            .setTtsEnabled(enabled);
                      },
                    ),
                  ],
                ),
                Text('Speaking speed', style: textTheme.labelSmall),
                Slider(
                  value: _ttsRate,
                  min: 0.15,
                  max: 0.85,
                  divisions: 7,
                  label: _ttsRate < 0.35
                      ? 'Slow'
                      : _ttsRate > 0.65
                      ? 'Fast'
                      : 'Balanced',
                  onChanged: (rate) async {
                    setState(() => _ttsRate = rate);
                    final preferences = await SharedPreferences.getInstance();
                    await preferences.setDouble('tts_rate', rate);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Task Notifications', style: textTheme.headlineSmall),
          const SizedBox(height: 10),
          PixelFrameCard(
            backgroundColor: palette.surfaceMist,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Check that notifications are enabled on this device.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                PixelButton(
                  label: 'Send Test Notification',
                  icon: Icons.notifications_active_outlined,
                  variant: PixelButtonVariant.paper,
                  expanded: true,
                  onPressed: _sendTestNotification,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Developer & Theme', style: textTheme.headlineSmall),
          const SizedBox(height: 10),
          PixelButton(
            label: 'Open Design System Sandbox',
            icon: Icons.palette_outlined,
            variant: PixelButtonVariant.paper,
            expanded: true,
            onPressed: () => context.push(AppRoutes.designSystem),
          ),
          const SizedBox(height: 14),
          PixelButton(
            label: 'Sign Out',
            icon: Icons.logout_rounded,
            variant: PixelButtonVariant.primary,
            expanded: true,
            onPressed: () =>
                ref.read(sessionControllerProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }
}

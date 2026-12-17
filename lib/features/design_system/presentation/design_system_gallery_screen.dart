import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_typography.dart';
import 'package:matcha_and_strawberry/core/widgets/companion_dialogue_box.dart';
import 'package:matcha_and_strawberry/core/widgets/mascot_avatar.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_bottom_nav_bar.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_button.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_frame_card.dart';
import 'package:matcha_and_strawberry/core/widgets/stationery_background.dart';
import 'package:matcha_and_strawberry/core/widgets/washi_badge.dart';

/// Holds the active mascot selection in the Phase 0 Design System sandbox.
class ActiveMascotNotifier extends Notifier<MascotKind> {
  @override
  MascotKind build() => MascotKind.matcha;

  void select(MascotKind kind) => state = kind;
}

final activeMascotProvider = NotifierProvider<ActiveMascotNotifier, MascotKind>(
  ActiveMascotNotifier.new,
);

/// Interactive Phase 0 gallery showcasing the Matcha & Strawberry design system.
class DesignSystemGalleryScreen extends ConsumerStatefulWidget {
  const DesignSystemGalleryScreen({super.key});

  @override
  ConsumerState<DesignSystemGalleryScreen> createState() =>
      _DesignSystemGalleryScreenState();
}

class _DesignSystemGalleryScreenState
    extends ConsumerState<DesignSystemGalleryScreen> {
  int _hydrationCups = 3;
  int _selectedTabIndex = 0;

  static const List<PixelNavItem> _navItems = [
    PixelNavItem(
      label: 'Today',
      icon: Icons.edit_calendar_outlined,
      activeIcon: Icons.edit_calendar,
    ),
    PixelNavItem(
      label: 'Wellness',
      icon: Icons.spa_outlined,
      activeIcon: Icons.spa,
    ),
    PixelNavItem(
      label: 'Companion',
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
    ),
    PixelNavItem(
      label: 'Settings',
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final activeMascot = ref.watch(activeMascotProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Matcha & Strawberry'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: WashiBadge(label: 'PHASE 0')),
          ),
        ],
      ),
      body: StationeryBackground(
        showMarginRule: true,
        child: _selectedTabIndex == 0
            ? _buildGalleryBody(context, palette, textTheme, activeMascot)
            : _buildUpcomingTabPreview(
                textTheme,
                activeMascot,
                _navItems[_selectedTabIndex].label,
              ),
      ),
      bottomNavigationBar: PixelBottomNavBar(
        items: _navItems,
        currentIndex: _selectedTabIndex,
        onTap: (index) => setState(() => _selectedTabIndex = index),
      ),
    );
  }

  Widget _buildGalleryBody(
    BuildContext context,
    AppPalette palette,
    TextTheme textTheme,
    MascotKind activeMascot,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(40, 20, 20, 32),
      children: [
        Text('AI Companion Dialogue', style: textTheme.headlineSmall),
        const SizedBox(height: 10),
        CompanionDialogueBox(
          mascot: activeMascot,
          statusLabel: 'Ready to plan',
          message: activeMascot == MascotKind.matcha
              ? 'Good evening! You have 2 calm study blocks open tomorrow morning. Want me to brew a gentle schedule?'
              : 'Hey! Remember to sip some water and leave 15 minutes of strawberry break time between tasks!',
          onSpeakTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'TTS preview will speak here in Phase 5 (${activeMascot.displayName}).',
                ),
                backgroundColor: palette.ink,
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            PixelButton(
              label: 'Matcha',
              variant: activeMascot == MascotKind.matcha
                  ? PixelButtonVariant.secondary
                  : PixelButtonVariant.paper,
              onPressed: () => ref
                  .read(activeMascotProvider.notifier)
                  .select(MascotKind.matcha),
            ),
            PixelButton(
              label: 'Strawberry',
              variant: activeMascot == MascotKind.strawberry
                  ? PixelButtonVariant.strawberry
                  : PixelButtonVariant.paper,
              onPressed: () => ref
                  .read(activeMascotProvider.notifier)
                  .select(MascotKind.strawberry),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text('Tactile Pixel Buttons', style: textTheme.headlineSmall),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            PixelButton(
              label: 'Plan My Day',
              icon: Icons.auto_awesome,
              variant: PixelButtonVariant.primary,
              onPressed: () {},
            ),
            PixelButton(
              label: 'Log Check-In',
              icon: Icons.spa_outlined,
              variant: PixelButtonVariant.secondary,
              onPressed: () {},
            ),
            PixelButton(
              label: 'Voice Note',
              icon: Icons.mic_none_rounded,
              variant: PixelButtonVariant.strawberry,
              onPressed: () {},
            ),
            PixelButton(
              label: 'Cancel',
              variant: PixelButtonVariant.paper,
              onPressed: () {},
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text('Stationery Cards & Badges', style: textTheme.headlineSmall),
        const SizedBox(height: 10),
        PixelFrameCard(
          backgroundColor: palette.cardMatcha,
          washiTapeColor: palette.accentStrawberry,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('09:30 - 10:15', style: AppTypography.tabularTime()),
                  const WashiBadge(
                    label: 'DEEP FOCUS',
                    icon: Icons.local_cafe_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Sketch pixel-art icons for Matcha & Strawberry',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Sample time-blocked card showing tabular numerals, pixel borders, and a washi-tape header.',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PixelFrameCard(
          backgroundColor: palette.surfaceMist,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Hydration Ritual', style: textTheme.titleMedium),
                  WashiBadge(
                    label: '$_hydrationCups / 8 CUPS',
                    backgroundColor: palette.accentStrawberry,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PixelButton(
                label: '+1 Cup Water',
                icon: Icons.water_drop_outlined,
                variant: PixelButtonVariant.secondary,
                onPressed: () => setState(() {
                  _hydrationCups = (_hydrationCups + 1) % 9;
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text('Notebook Input Field', style: textTheme.headlineSmall),
        const SizedBox(height: 10),
        const TextField(
          decoration: InputDecoration(
            labelText: 'Quick Inbox Task',
            hintText: 'e.g. Buy strawberry mochi & review notes',
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingTabPreview(
    TextTheme textTheme,
    MascotKind activeMascot,
    String tabLabel,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(40, 24, 20, 32),
      children: [
        Text('$tabLabel Tab', style: textTheme.headlineSmall),
        const SizedBox(height: 12),
        CompanionDialogueBox(
          mascot: activeMascot,
          statusLabel: 'Coming soon',
          message:
              'The $tabLabel view will come alive in the upcoming phases. Tap "Today" below to return to the Phase 0 component sandbox!',
        ),
      ],
    );
  }
}

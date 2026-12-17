import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_theme.dart';
import 'package:matcha_and_strawberry/core/theme/app_typography.dart';
import 'package:matcha_and_strawberry/core/widgets/companion_dialogue_box.dart';
import 'package:matcha_and_strawberry/core/widgets/mascot_avatar.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_button.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_frame_card.dart';
import 'package:matcha_and_strawberry/core/widgets/stationery_background.dart';
import 'package:matcha_and_strawberry/core/widgets/washi_badge.dart';
import 'package:matcha_and_strawberry/features/auth/domain/user_profile.dart';
import 'package:matcha_and_strawberry/features/auth/presentation/auth_controller.dart';

/// Three-step cozy onboarding flow collecting name, mascot, and daily rhythm.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameController = TextEditingController();

  int _step = 0;
  MascotKind _selectedMascot = MascotKind.matcha;
  TimeOfDay _wakeTime = const TimeOfDay(hour: 7, minute: 30);
  TimeOfDay _sleepTime = const TimeOfDay(hour: 23, minute: 0);
  EnergyChronotype _chronotype = EnergyChronotype.morning;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _pickTime({required bool isWake}) async {
    final initial = isWake ? _wakeTime : _sleepTime;
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    setState(() {
      if (isWake) {
        _wakeTime = picked;
      } else {
        _sleepTime = picked;
      }
    });
  }

  Future<void> _nextOrFinish() async {
    setState(() => _errorMessage = null);

    if (_step == 0 && _nameController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please share a name or nickname first!');
      return;
    }

    if (_step < 2) {
      setState(() => _step += 1);
      return;
    }

    setState(() => _isSaving = true);
    final error = await ref
        .read(sessionControllerProvider.notifier)
        .completeOnboarding(
          displayName: _nameController.text.trim(),
          mascot: _selectedMascot,
          wakeTime: _formatTimeOfDay(_wakeTime),
          sleepTime: _formatTimeOfDay(_sleepTime),
          chronotype: _chronotype,
        );

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _errorMessage = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personalize Notebook'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: WashiBadge(
                label: 'STEP ${_step + 1} / 3',
                backgroundColor: palette.accentStrawberry,
              ),
            ),
          ),
        ],
      ),
      body: StationeryBackground(
        showMarginRule: true,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(40, 20, 20, 24),
                  children: [
                    _StepProgressBar(currentStep: _step),
                    const SizedBox(height: 18),
                    CompanionDialogueBox(
                      mascot: _selectedMascot,
                      statusLabel: 'Onboarding',
                      message: switch (_step) {
                        0 =>
                          'Nice to meet you! What name should I write on the cover of your planner?',
                        1 =>
                          'Pick who will cheer you on and help balance your daily tasks!',
                        _ =>
                          'Tell me your usual wake, sleep, and peak energy hours so AI scheduling never overbooks you.',
                      },
                    ),
                    const SizedBox(height: 20),
                    if (_step == 0) _buildNameStep(palette, textTheme),
                    if (_step == 1) _buildMascotStep(palette, textTheme),
                    if (_step == 2) _buildRhythmStep(palette, textTheme),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 14),
                      PixelFrameCard(
                        backgroundColor: palette.accentStrawberry,
                        shadowOffset: const Offset(2, 2),
                        padding: const EdgeInsets.all(10),
                        child: Text(_errorMessage!, style: textTheme.bodySmall),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: BoxDecoration(
                  color: palette.paperBackground,
                  border: Border(
                    top: BorderSide(
                      color: palette.ink,
                      width: AppTheme.borderWidth,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    if (_step > 0) ...[
                      Expanded(
                        child: PixelButton(
                          label: 'Back',
                          variant: PixelButtonVariant.paper,
                          expanded: true,
                          onPressed: _isSaving
                              ? null
                              : () => setState(() {
                                  _step -= 1;
                                  _errorMessage = null;
                                }),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 2,
                      child: PixelButton(
                        label: _isSaving
                            ? 'Saving...'
                            : (_step == 2 ? 'Start Planning' : 'Next Step'),
                        icon: _step == 2
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        variant: PixelButtonVariant.primary,
                        expanded: true,
                        onPressed: _isSaving ? null : _nextOrFinish,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNameStep(AppPalette palette, TextTheme textTheme) {
    return PixelFrameCard(
      backgroundColor: palette.surfaceMist,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your Name or Nickname', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Display Name',
              hintText: 'e.g. Jane',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMascotStep(AppPalette palette, TextTheme textTheme) {
    return Column(
      children: [
        for (final kind in MascotKind.values) ...[
          GestureDetector(
            onTap: () => setState(() => _selectedMascot = kind),
            child: PixelFrameCard(
              backgroundColor: _selectedMascot == kind
                  ? (kind == MascotKind.matcha
                        ? palette.cardMatcha
                        : palette.accentStrawberry)
                  : palette.surfaceMist,
              child: Row(
                children: [
                  MascotAvatar(kind: kind, size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              kind.displayName,
                              style: textTheme.titleMedium,
                            ),
                            if (_selectedMascot == kind) ...[
                              const SizedBox(width: 8),
                              const WashiBadge(label: 'SELECTED'),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(kind.tagline, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildRhythmStep(AppPalette palette, TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PixelFrameCard(
          backgroundColor: palette.surfaceMist,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Active Hours', style: textTheme.titleMedium),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _TimeTile(
                      label: 'Wake Up',
                      value: _formatTimeOfDay(_wakeTime),
                      onTap: () => _pickTime(isWake: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimeTile(
                      label: 'Wind Down',
                      value: _formatTimeOfDay(_sleepTime),
                      onTap: () => _pickTime(isWake: false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Peak Energy Window', style: textTheme.headlineSmall),
        const SizedBox(height: 10),
        for (final option in EnergyChronotype.values) ...[
          GestureDetector(
            onTap: () => setState(() => _chronotype = option),
            child: PixelFrameCard(
              backgroundColor: _chronotype == option
                  ? palette.cardMatcha
                  : palette.surfaceMist,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    _chronotype == option
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: palette.ink,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(option.label, style: textTheme.titleSmall),
                        Text(option.hint, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _StepProgressBar extends StatelessWidget {
  const _StepProgressBar({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          Expanded(
            child: Container(
              height: 10,
              decoration: BoxDecoration(
                color: i <= currentStep
                    ? palette.primaryBerry
                    : palette.surfaceMist,
                border: Border.all(color: palette.ink, width: 1.5),
              ),
            ),
          ),
          if (i < 2) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: palette.paperBackground,
          borderRadius: BorderRadius.circular(AppTheme.pixelRadius),
          border: Border.all(color: palette.ink, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: textTheme.labelSmall),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(value, style: AppTypography.tabularTime(fontSize: 16)),
                Icon(Icons.schedule, size: 16, color: palette.ink),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

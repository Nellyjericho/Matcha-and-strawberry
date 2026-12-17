import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_theme.dart';
import 'package:matcha_and_strawberry/core/widgets/companion_dialogue_box.dart';
import 'package:matcha_and_strawberry/core/widgets/mascot_avatar.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_button.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_frame_card.dart';
import 'package:matcha_and_strawberry/core/widgets/washi_badge.dart';
import 'package:matcha_and_strawberry/features/auth/presentation/auth_controller.dart';
import 'package:matcha_and_strawberry/features/wellness/domain/habit_item.dart';
import 'package:matcha_and_strawberry/features/wellness/domain/wellness_checkin.dart';
import 'package:matcha_and_strawberry/features/wellness/presentation/wellness_controller.dart';
import 'package:matcha_and_strawberry/features/wellness/presentation/widgets/habit_editor_sheet.dart';

/// Wellness check-in, hydration tracker, and gentle daily rituals screen.
class WellnessScreen extends ConsumerWidget {
  const WellnessScreen({super.key});

  String _companionMessage(WellnessCheckin checkin) {
    if (checkin.moodTag == MoodTag.anxious ||
        checkin.moodTag == MoodTag.stressed ||
        checkin.moodTag == MoodTag.overwhelmed) {
      return 'Take one slow breath. Let\'s shrink today\'s goals to only what truly matters and add an extra rest block.';
    }
    if (checkin.moodTag == MoodTag.sad ||
        checkin.moodTag == MoodTag.lonely ||
        checkin.moodTag == MoodTag.disappointed ||
        checkin.moodTag == MoodTag.frustrated) {
      return 'That sounds like a tender feeling to carry. You don\'t have to fix it right now; let\'s make room for a small, kind next step.';
    }
    if (checkin.moodTag == MoodTag.sleepy || checkin.energyLevel <= 2) {
      return 'Energy feels gentle today—lean into low-energy tasks and remember a warm sip of water!';
    }
    if (checkin.moodTag == MoodTag.energized ||
        checkin.moodTag == MoodTag.happy ||
        checkin.moodTag == MoodTag.grateful ||
        checkin.moodTag == MoodTag.excited ||
        checkin.moodTag == MoodTag.hopeful ||
        checkin.moodTag == MoodTag.proud ||
        checkin.moodTag == MoodTag.content ||
        checkin.energyLevel >= 4) {
      return 'You\'ve got steady energy right now! Great time for a focused block before taking a cozy strawberry break.';
    }
    return 'Checking in gently helps me tailor your schedule around how you actually feel—never the other way around.';
  }

  Future<void> _openAddHabit(BuildContext context, WidgetRef ref) async {
    final draft = await HabitEditorSheet.show(context);
    if (draft == null) return;

    await ref
        .read(wellnessControllerProvider.notifier)
        .addHabit(
          title: draft.title,
          iconKey: draft.iconKey,
          timeOfDay: draft.timeOfDay,
        );
  }

  Future<void> _openReflectionDialog(
    BuildContext context,
    WidgetRef ref,
    WellnessCheckin checkin,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _ReflectionDialog(
        checkin: checkin,
        onSave: ({required sleepHours, required journalNote}) {
          return ref
              .read(wellnessControllerProvider.notifier)
              .saveReflection(sleepHours: sleepHours, journalNote: journalNote);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final mascot =
        ref.watch(sessionControllerProvider).value?.profile?.companionMascot ??
        MascotKind.strawberry;

    final wellnessAsync = ref.watch(wellnessControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Wellness'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: WashiBadge(
                label: DateFormat('MMM d')
                    .format(wellnessAsync.value?.date ?? DateTime.now())
                    .toUpperCase(),
                backgroundColor: palette.accentStrawberry,
              ),
            ),
          ),
        ],
      ),
      body: wellnessAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: palette.primaryBerry),
        ),
        error: (error, _) => ListView(
          padding: const EdgeInsets.fromLTRB(40, 24, 20, 32),
          children: [
            PixelFrameCard(
              backgroundColor: palette.accentStrawberry,
              child: Text(
                'Could not load wellness data: $error',
                style: textTheme.bodySmall,
              ),
            ),
          ],
        ),
        data: (state) {
          final checkin = state.checkin;

          return ListView(
            padding: const EdgeInsets.fromLTRB(40, 18, 20, 32),
            children: [
              CompanionDialogueBox(
                mascot: mascot,
                statusLabel: checkin.moodTag.label,
                message: _companionMessage(checkin),
              ),
              const SizedBox(height: 20),
              Text('Mood & Energy Check-In', style: textTheme.headlineSmall),
              const SizedBox(height: 10),
              PixelFrameCard(
                backgroundColor: palette.surfaceMist,
                washiTapeColor: palette.accentStrawberry,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in MoodTag.values)
                          GestureDetector(
                            onTap: () => ref
                                .read(wellnessControllerProvider.notifier)
                                .selectMoodTag(tag),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: checkin.moodTag == tag
                                    ? tag.chipColor(palette)
                                    : palette.paperBackground,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.pixelRadius,
                                ),
                                border: Border.all(
                                  color: palette.ink,
                                  width: checkin.moodTag == tag ? 2.0 : 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(tag.icon, size: 15, color: palette.ink),
                                  const SizedBox(width: 5),
                                  Text(tag.label, style: textTheme.labelSmall),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _PixelMeterRow(
                      label: 'Mood',
                      value: checkin.moodLevel,
                      activeColor: palette.accentStrawberry,
                      onSelect: (v) => ref
                          .read(wellnessControllerProvider.notifier)
                          .setMoodLevel(v),
                    ),
                    const SizedBox(height: 12),
                    _PixelMeterRow(
                      label: 'Energy',
                      value: checkin.energyLevel,
                      activeColor: palette.accentSage,
                      onSelect: (v) => ref
                          .read(wellnessControllerProvider.notifier)
                          .setEnergyLevel(v),
                    ),
                    const SizedBox(height: 14),
                    if (checkin.sleepHours != null ||
                        (checkin.journalNote?.isNotEmpty ?? false)) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: palette.paperBackground,
                          borderRadius: BorderRadius.circular(
                            AppTheme.pixelRadius,
                          ),
                          border: Border.all(color: palette.ink, width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (checkin.sleepHours != null)
                              Text(
                                'Sleep: ${checkin.sleepHours} hrs',
                                style: textTheme.labelSmall,
                              ),
                            if (checkin.journalNote?.isNotEmpty ?? false) ...[
                              if (checkin.sleepHours != null)
                                const SizedBox(height: 4),
                              Text(
                                checkin.journalNote!,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    PixelButton(
                      label: 'Sleep & Reflection Note',
                      icon: Icons.edit_note_rounded,
                      variant: PixelButtonVariant.paper,
                      expanded: true,
                      onPressed: () =>
                          _openReflectionDialog(context, ref, checkin),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text('Hydration Ritual', style: textTheme.headlineSmall),
              const SizedBox(height: 10),
              PixelFrameCard(
                backgroundColor: palette.cardMatcha,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Daily Cups', style: textTheme.titleMedium),
                        WashiBadge(
                          label: '${checkin.hydrationCups} / 8 CUPS',
                          backgroundColor: palette.accentStrawberry,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (var i = 1; i <= 8; i++) ...[
                          Expanded(
                            child: Container(
                              height: 14,
                              decoration: BoxDecoration(
                                color: i <= checkin.hydrationCups
                                    ? palette.accentSage
                                    : palette.paperBackground,
                                border: Border.all(
                                  color: palette.ink,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          if (i < 8) const SizedBox(width: 4),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: PixelButton(
                            label: '-1 Cup',
                            variant: PixelButtonVariant.paper,
                            expanded: true,
                            onPressed: checkin.hydrationCups > 0
                                ? () => ref
                                      .read(wellnessControllerProvider.notifier)
                                      .adjustHydration(-1)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: PixelButton(
                            label: '+1 Cup Water',
                            icon: Icons.water_drop_outlined,
                            variant: PixelButtonVariant.secondary,
                            expanded: true,
                            onPressed: () => ref
                                .read(wellnessControllerProvider.notifier)
                                .adjustHydration(1),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Daily Rituals', style: textTheme.headlineSmall),
                  WashiBadge(
                    label:
                        '${state.completedHabitCount} / ${state.habits.length} DONE',
                    backgroundColor: palette.cardMatcha,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (state.habits.isEmpty)
                PixelFrameCard(
                  backgroundColor: palette.surfaceMist,
                  child: Text(
                    'No daily rituals yet. Add a gentle habit like Morning Tea or Stretching!',
                    style: textTheme.bodySmall,
                  ),
                )
              else
                for (final habit in state.habits) ...[
                  _HabitCard(
                    habit: habit,
                    completed: state.completedHabitIds.contains(habit.id),
                    onToggle: () => ref
                        .read(wellnessControllerProvider.notifier)
                        .toggleHabit(habit),
                    onDelete: () => ref
                        .read(wellnessControllerProvider.notifier)
                        .deleteHabit(habit.id),
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 6),
              PixelButton(
                label: 'Add Daily Ritual',
                icon: Icons.add_rounded,
                variant: PixelButtonVariant.primary,
                expanded: true,
                onPressed: () => _openAddHabit(context, ref),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PixelMeterRow extends StatelessWidget {
  const _PixelMeterRow({
    required this.label,
    required this.value,
    required this.activeColor,
    required this.onSelect,
  });

  final String label;
  final int value;
  final Color activeColor;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        SizedBox(width: 62, child: Text(label, style: textTheme.titleSmall)),
        for (var i = 1; i <= 5; i++) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onSelect(i),
              child: Container(
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i <= value ? activeColor : palette.paperBackground,
                  borderRadius: BorderRadius.circular(AppTheme.pixelRadius),
                  border: Border.all(color: palette.ink, width: 1.5),
                ),
                child: Text('$i', style: textTheme.labelSmall),
              ),
            ),
          ),
          if (i < 5) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.completed,
    required this.onToggle,
    required this.onDelete,
  });

  final HabitItem habit;
  final bool completed;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return PixelFrameCard(
      backgroundColor: completed ? palette.cardMatcha : palette.surfaceMist,
      padding: const EdgeInsets.fromLTRB(8, 10, 6, 10),
      child: Row(
        children: [
          IconButton(
            onPressed: onToggle,
            icon: Icon(
              completed
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              color: palette.ink,
            ),
          ),
          Icon(habit.iconKey.icon, size: 20, color: palette.ink),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.title,
                  style: textTheme.titleSmall?.copyWith(
                    decoration: completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                WashiBadge(
                  label: habit.targetTimeOfDay.label.toUpperCase(),
                  backgroundColor: palette.paperBackground,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete ritual',
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: palette.ink.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReflectionDialog extends StatefulWidget {
  const _ReflectionDialog({required this.checkin, required this.onSave});

  final WellnessCheckin checkin;
  final Future<void> Function({
    required double? sleepHours,
    required String journalNote,
  })
  onSave;

  @override
  State<_ReflectionDialog> createState() => _ReflectionDialogState();
}

class _ReflectionDialogState extends State<_ReflectionDialog> {
  late final TextEditingController _sleepController;
  late final TextEditingController _noteController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _sleepController = TextEditingController(
      text: widget.checkin.sleepHours != null
          ? widget.checkin.sleepHours.toString()
          : '',
    );
    _noteController = TextEditingController(
      text: widget.checkin.journalNote ?? '',
    );
  }

  @override
  void dispose() {
    _sleepController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);
    try {
      await widget.onSave(
        sleepHours: double.tryParse(_sleepController.text.trim()),
        journalNote: _noteController.text,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save your reflection.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AlertDialog(
      backgroundColor: palette.paperBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.pixelRadius),
        side: BorderSide(color: palette.ink, width: AppTheme.borderWidth),
      ),
      title: const Text('Sleep & Reflection'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _sleepController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Sleep Hours (Optional)',
                hintText: 'e.g. 7.5',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Gentle Note',
                hintText: 'How is your mind and body feeling today?',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        PixelButton(
          label: _isSaving ? 'Saving…' : 'Save',
          variant: PixelButtonVariant.primary,
          onPressed: _isSaving ? null : _save,
        ),
      ],
    );
  }
}

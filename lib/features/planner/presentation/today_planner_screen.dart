import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/widgets/companion_dialogue_box.dart';
import 'package:matcha_and_strawberry/core/widgets/mascot_avatar.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_button.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_frame_card.dart';
import 'package:matcha_and_strawberry/core/widgets/washi_badge.dart';
import 'package:matcha_and_strawberry/features/auth/presentation/auth_controller.dart';
import 'package:matcha_and_strawberry/features/planner/domain/task_item.dart';
import 'package:matcha_and_strawberry/features/planner/presentation/planner_controller.dart';
import 'package:matcha_and_strawberry/features/planner/presentation/widgets/task_card.dart';
import 'package:matcha_and_strawberry/features/planner/presentation/widgets/task_editor_sheet.dart';

/// Main daily stationery notebook showing time-blocked tasks and the task inbox.
class TodayPlannerScreen extends ConsumerWidget {
  const TodayPlannerScreen({super.key});

  static final DateFormat _dayFormat = DateFormat('EEE, MMM d');

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _openCreateSheet(
    BuildContext context,
    WidgetRef ref,
    DateTime selectedDate,
  ) async {
    final draft = await TaskEditorSheet.show(
      context,
      selectedDate: selectedDate,
    );
    if (draft == null) return;

    await ref
        .read(plannerControllerProvider.notifier)
        .createTask(
          title: draft.title,
          notes: draft.notes,
          category: draft.category,
          priority: draft.priority,
          energyRequired: draft.energyRequired,
          estimatedMinutes: draft.estimatedMinutes,
          scheduledStart: draft.scheduledStart,
        );
  }

  Future<void> _openEditSheet(
    BuildContext context,
    WidgetRef ref,
    DateTime selectedDate,
    TaskItem task,
  ) async {
    final draft = await TaskEditorSheet.show(
      context,
      selectedDate: selectedDate,
      existingTask: task,
    );
    if (draft == null) return;

    final scheduledEnd = draft.scheduledStart?.add(
      Duration(minutes: draft.estimatedMinutes),
    );
    final updated = task.copyWith(
      title: draft.title,
      notes: draft.notes,
      clearNotes: draft.notes == null,
      category: draft.category,
      priority: draft.priority,
      energyRequired: draft.energyRequired,
      estimatedMinutes: draft.estimatedMinutes,
      scheduledStart: draft.scheduledStart,
      scheduledEnd: scheduledEnd,
      clearSchedule: draft.scheduledStart == null,
      status: task.isCompleted
          ? TaskStatus.completed
          : (draft.scheduledStart == null
                ? TaskStatus.inbox
                : TaskStatus.scheduled),
    );

    await ref.read(plannerControllerProvider.notifier).updateTask(updated);
  }

  Future<void> _assignTimeBlock(
    BuildContext context,
    WidgetRef ref,
    DateTime selectedDate,
    TaskItem task,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked == null) return;

    final start = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      picked.hour,
      picked.minute,
    );
    await ref
        .read(plannerControllerProvider.notifier)
        .scheduleTask(task, start);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final selectedDate = ref.watch(selectedDateProvider);
    final isToday = _isSameDay(selectedDate, DateTime.now());
    final session = ref.watch(sessionControllerProvider).value;
    final profile = session?.profile;
    final mascot = profile?.companionMascot ?? MascotKind.matcha;
    final name = (profile?.displayName.isNotEmpty ?? false)
        ? profile!.displayName
        : 'Friend';

    final tasksAsync = ref.watch(plannerControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          isToday
              ? 'Today, ${DateFormat('MMM d').format(selectedDate)}'
              : _dayFormat.format(selectedDate),
        ),
        actions: [
          IconButton(
            tooltip: 'Previous day',
            onPressed: () =>
                ref.read(selectedDateProvider.notifier).previousDay(),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          if (!isToday)
            TextButton(
              onPressed: () =>
                  ref.read(selectedDateProvider.notifier).goToToday(),
              child: Text('TODAY', style: textTheme.labelMedium),
            ),
          IconButton(
            tooltip: 'Next day',
            onPressed: () => ref.read(selectedDateProvider.notifier).nextDay(),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: palette.primaryBerry,
        backgroundColor: palette.paperBackground,
        onRefresh: () => ref.read(plannerControllerProvider.notifier).refresh(),
        child: tasksAsync.when(
          loading: () => Center(
            child: CircularProgressIndicator(color: palette.primaryBerry),
          ),
          error: (error, _) => ListView(
            padding: const EdgeInsets.fromLTRB(40, 24, 20, 32),
            children: [
              PixelFrameCard(
                backgroundColor: palette.accentStrawberry,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Could not load tasks', style: textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text('$error', style: textTheme.bodySmall),
                    const SizedBox(height: 12),
                    PixelButton(
                      label: 'Retry',
                      variant: PixelButtonVariant.paper,
                      onPressed: () => ref
                          .read(plannerControllerProvider.notifier)
                          .refresh(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          data: (tasks) {
            final timelineTasks =
                tasks
                    .where(
                      (t) =>
                          t.status != TaskStatus.inbox &&
                          t.isScheduledForDate(selectedDate),
                    )
                    .toList()
                  ..sort(
                    (a, b) => a.scheduledStart!.compareTo(b.scheduledStart!),
                  );

            final inboxTasks = tasks
                .where(
                  (t) =>
                      t.status == TaskStatus.inbox || t.scheduledStart == null,
                )
                .toList();

            final remainingBlocks = timelineTasks
                .where((t) => !t.isCompleted)
                .length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(40, 18, 20, 32),
              children: [
                CompanionDialogueBox(
                  mascot: mascot,
                  statusLabel: isToday
                      ? 'Today'
                      : _dayFormat.format(selectedDate),
                  message: remainingBlocks == 0
                      ? 'Hi $name! Your timeline is open (${inboxTasks.length} in inbox). Tap "+ Add Task" whenever you are ready to plan a block.'
                      : 'You have $remainingBlocks time block${remainingBlocks == 1 ? '' : 's'} left today, $name. Remember to keep breathing room between blocks!',
                ),
                const SizedBox(height: 14),
                PixelButton(
                  label: 'Add Task or Time Block',
                  icon: Icons.add_rounded,
                  variant: PixelButtonVariant.primary,
                  expanded: true,
                  onPressed: () => _openCreateSheet(context, ref, selectedDate),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Timeline', style: textTheme.headlineSmall),
                    WashiBadge(
                      label: '${timelineTasks.length} BLOCKS',
                      backgroundColor: palette.cardMatcha,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (timelineTasks.isEmpty)
                  PixelFrameCard(
                    backgroundColor: palette.surfaceMist,
                    child: Text(
                      'No time blocks on ${_dayFormat.format(selectedDate)} yet. Create one above or assign a task from your Inbox below!',
                      style: textTheme.bodySmall,
                    ),
                  )
                else
                  for (final task in timelineTasks) ...[
                    TaskCard(
                      task: task,
                      onToggleComplete: () => ref
                          .read(plannerControllerProvider.notifier)
                          .toggleCompleted(task),
                      onEdit: () =>
                          _openEditSheet(context, ref, selectedDate, task),
                      onDelete: () => ref
                          .read(plannerControllerProvider.notifier)
                          .deleteTask(task.id),
                      onMoveToInbox: () => ref
                          .read(plannerControllerProvider.notifier)
                          .moveToInbox(task),
                    ),
                    const SizedBox(height: 12),
                  ],
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Task Inbox', style: textTheme.headlineSmall),
                    WashiBadge(
                      label: '${inboxTasks.length} WAITING',
                      backgroundColor: palette.accentStrawberry,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (inboxTasks.isEmpty)
                  PixelFrameCard(
                    backgroundColor: palette.surfaceMist,
                    child: Text(
                      'Your inbox is clear! Capture unscheduled ideas here anytime.',
                      style: textTheme.bodySmall,
                    ),
                  )
                else
                  for (final task in inboxTasks) ...[
                    TaskCard(
                      task: task,
                      onToggleComplete: () => ref
                          .read(plannerControllerProvider.notifier)
                          .toggleCompleted(task),
                      onEdit: () =>
                          _openEditSheet(context, ref, selectedDate, task),
                      onDelete: () => ref
                          .read(plannerControllerProvider.notifier)
                          .deleteTask(task.id),
                      onScheduleTap: () =>
                          _assignTimeBlock(context, ref, selectedDate, task),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}

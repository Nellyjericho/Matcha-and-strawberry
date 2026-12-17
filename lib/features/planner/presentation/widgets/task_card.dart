import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_typography.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_frame_card.dart';
import 'package:matcha_and_strawberry/core/widgets/washi_badge.dart';
import 'package:matcha_and_strawberry/features/planner/domain/task_item.dart';

/// Stationery card displaying either a time-blocked task or an inbox item.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
    this.onScheduleTap,
    this.onMoveToInbox,
  });

  final TaskItem task;
  final VoidCallback onToggleComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onScheduleTap;
  final VoidCallback? onMoveToInbox;

  static final DateFormat _timeFormat = DateFormat('HH:mm');

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final isScheduled = task.scheduledStart != null;

    final cardColor = task.isCompleted
        ? palette.surfaceMist.withValues(alpha: 0.72)
        : (isScheduled ? palette.cardMatcha : palette.surfaceMist);

    final timeRange = isScheduled && task.scheduledEnd != null
        ? '${_timeFormat.format(task.scheduledStart!.toLocal())} - ${_timeFormat.format(task.scheduledEnd!.toLocal())}'
        : null;

    return PixelFrameCard(
      backgroundColor: cardColor,
      washiTapeColor: isScheduled && !task.isCompleted
          ? palette.accentStrawberry
          : null,
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: onToggleComplete,
            tooltip: task.isCompleted ? 'Mark incomplete' : 'Mark complete',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              task.isCompleted
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              color: task.isCompleted ? palette.accentSage : palette.ink,
              size: 24,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (timeRange != null) ...[
                  Text(
                    timeRange,
                    style: AppTypography.tabularTime(fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  task.title,
                  style: textTheme.titleMedium?.copyWith(
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                    color: task.isCompleted
                        ? palette.ink.withValues(alpha: 0.55)
                        : palette.ink,
                  ),
                ),
                if (task.notes != null && task.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    task.notes!,
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.ink.withValues(alpha: 0.78),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    WashiBadge(
                      label: task.category.label.toUpperCase(),
                      icon: task.category.icon,
                      backgroundColor: task.category.badgeColor(palette),
                    ),
                    WashiBadge(
                      label: '${task.estimatedMinutes}M',
                      backgroundColor: palette.paperBackground,
                    ),
                    if (task.priority == 3)
                      WashiBadge(
                        label: 'PRIORITY',
                        backgroundColor: palette.accentStrawberry,
                      ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<_TaskAction>(
            icon: Icon(Icons.more_vert, color: palette.ink, size: 20),
            color: palette.paperBackground,
            onSelected: (action) {
              switch (action) {
                case _TaskAction.schedule:
                  onScheduleTap?.call();
                case _TaskAction.moveToInbox:
                  onMoveToInbox?.call();
                case _TaskAction.edit:
                  onEdit();
                case _TaskAction.delete:
                  onDelete();
              }
            },
            itemBuilder: (context) => [
              if (onScheduleTap != null)
                const PopupMenuItem(
                  value: _TaskAction.schedule,
                  child: Text('Assign Time Block'),
                ),
              if (onMoveToInbox != null)
                const PopupMenuItem(
                  value: _TaskAction.moveToInbox,
                  child: Text('Move to Inbox'),
                ),
              const PopupMenuItem(
                value: _TaskAction.edit,
                child: Text('Edit Task'),
              ),
              const PopupMenuItem(
                value: _TaskAction.delete,
                child: Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _TaskAction { schedule, moveToInbox, edit, delete }

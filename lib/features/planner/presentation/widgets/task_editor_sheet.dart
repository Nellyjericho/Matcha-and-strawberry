import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/theme/app_theme.dart';
import 'package:matcha_and_strawberry/core/theme/app_typography.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_button.dart';
import 'package:matcha_and_strawberry/features/planner/domain/task_item.dart';

/// Value returned when the user saves from [TaskEditorSheet].
class TaskDraft {
  const TaskDraft({
    required this.title,
    this.notes,
    required this.category,
    required this.priority,
    required this.energyRequired,
    required this.estimatedMinutes,
    this.scheduledStart,
  });

  final String title;
  final String? notes;
  final TaskCategory category;
  final int priority;
  final TaskEnergy energyRequired;
  final int estimatedMinutes;
  final DateTime? scheduledStart;
}

/// Modal stationery sheet for creating or editing a [TaskItem].
class TaskEditorSheet extends StatefulWidget {
  const TaskEditorSheet({
    super.key,
    required this.selectedDate,
    this.existingTask,
  });

  final DateTime selectedDate;
  final TaskItem? existingTask;

  static Future<TaskDraft?> show(
    BuildContext context, {
    required DateTime selectedDate,
    TaskItem? existingTask,
  }) {
    return showModalBottomSheet<TaskDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskEditorSheet(
        selectedDate: selectedDate,
        existingTask: existingTask,
      ),
    );
  }

  @override
  State<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends State<TaskEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;

  late TaskCategory _category;
  late int _priority;
  late TaskEnergy _energy;
  late int _estimatedMinutes;
  late bool _isScheduled;
  late TimeOfDay _startTime;

  static const List<int> _durationOptions = [15, 30, 45, 60, 90];

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTask;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _category = existing?.category ?? TaskCategory.focus;
    _priority = existing?.priority ?? 2;
    _energy = existing?.energyRequired ?? TaskEnergy.medium;
    _estimatedMinutes = existing?.estimatedMinutes ?? 30;
    _isScheduled = existing?.scheduledStart != null;
    final localStart = existing?.scheduledStart?.toLocal();
    _startTime = localStart != null
        ? TimeOfDay(hour: localStart.hour, minute: localStart.minute)
        : const TimeOfDay(hour: 10, minute: 0);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null) {
      setState(() => _startTime = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    DateTime? scheduledStart;
    if (_isScheduled) {
      final base =
          widget.existingTask?.scheduledStart?.toLocal() ?? widget.selectedDate;
      scheduledStart = DateTime(
        base.year,
        base.month,
        base.day,
        _startTime.hour,
        _startTime.minute,
      );
    }

    Navigator.of(context).pop(
      TaskDraft(
        title: _titleController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        category: _category,
        priority: _priority,
        energyRequired: _energy,
        estimatedMinutes: _estimatedMinutes,
        scheduledStart: scheduledStart,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final dateLabel = DateFormat('EEE, MMM d').format(widget.selectedDate);

    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        decoration: BoxDecoration(
          color: palette.paperBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          border: Border(
            top: BorderSide(color: palette.ink, width: AppTheme.borderWidth),
            left: BorderSide(color: palette.ink, width: AppTheme.borderWidth),
            right: BorderSide(color: palette.ink, width: AppTheme.borderWidth),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.existingTask == null
                              ? 'New Task'
                              : 'Edit Task',
                          style: textTheme.headlineSmall,
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(Icons.close, color: palette.ink),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _titleController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Task Title',
                              hintText: 'e.g. Read 20 pages with iced matcha',
                            ),
                            validator: (value) {
                              if ((value ?? '').trim().isEmpty) {
                                return 'Please enter a task title.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _notesController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Notes (Optional)',
                              hintText: 'Any gentle details or links...',
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text('Category', style: textTheme.labelLarge),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final cat in TaskCategory.values)
                                _PixelSelectChip(
                                  label: cat.label,
                                  selected: _category == cat,
                                  selectedColor: cat.badgeColor(palette),
                                  onTap: () => setState(() => _category = cat),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text('Duration', style: textTheme.labelLarge),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final mins in _durationOptions)
                                _PixelSelectChip(
                                  label: '${mins}m',
                                  selected: _estimatedMinutes == mins,
                                  selectedColor: palette.accentStrawberry,
                                  onTap: () =>
                                      setState(() => _estimatedMinutes = mins),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text('Energy Needed', style: textTheme.labelLarge),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final energy in TaskEnergy.values)
                                _PixelSelectChip(
                                  label: energy.label,
                                  selected: _energy == energy,
                                  selectedColor: palette.cardMatcha,
                                  onTap: () => setState(() => _energy = energy),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: palette.surfaceMist,
                              borderRadius: BorderRadius.circular(
                                AppTheme.pixelRadius,
                              ),
                              border: Border.all(
                                color: palette.ink,
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Time Block ($dateLabel)',
                                        style: textTheme.titleSmall,
                                      ),
                                    ),
                                    Switch(
                                      value: _isScheduled,
                                      activeThumbColor: palette.primaryBerry,
                                      onChanged: (val) =>
                                          setState(() => _isScheduled = val),
                                    ),
                                  ],
                                ),
                                if (_isScheduled) ...[
                                  const Divider(),
                                  InkWell(
                                    onTap: _pickStartTime,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Start Time',
                                            style: textTheme.bodyMedium,
                                          ),
                                          Text(
                                            '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
                                            style: AppTypography.tabularTime(
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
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
                    child: PixelButton(
                      label: widget.existingTask == null
                          ? (_isScheduled ? 'Schedule Task' : 'Add to Inbox')
                          : 'Save Changes',
                      icon: Icons.check_rounded,
                      variant: PixelButtonVariant.primary,
                      expanded: true,
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PixelSelectChip extends StatelessWidget {
  const _PixelSelectChip({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? selectedColor : palette.surfaceMist,
          borderRadius: BorderRadius.circular(AppTheme.pixelRadius),
          border: Border.all(color: palette.ink, width: selected ? 2.0 : 1.5),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

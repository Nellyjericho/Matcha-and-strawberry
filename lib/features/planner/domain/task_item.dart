import 'package:flutter/material.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';

/// Task category aligned with `public.tasks.category` check constraints.
enum TaskCategory {
  focus(storageValue: 'focus', label: 'Focus', icon: Icons.local_cafe_outlined),
  study(storageValue: 'study', label: 'Study', icon: Icons.menu_book_outlined),
  selfCare(
    storageValue: 'self_care',
    label: 'Self-Care',
    icon: Icons.spa_outlined,
  ),
  errands(
    storageValue: 'errands',
    label: 'Errands',
    icon: Icons.shopping_bag_outlined,
  ),
  rest(storageValue: 'rest', label: 'Rest', icon: Icons.bedtime_outlined);

  const TaskCategory({
    required this.storageValue,
    required this.label,
    required this.icon,
  });

  final String storageValue;
  final String label;
  final IconData icon;

  Color badgeColor(AppPalette palette) => switch (this) {
    TaskCategory.focus => palette.cardMatcha,
    TaskCategory.study => palette.surfaceMist,
    TaskCategory.selfCare => palette.accentStrawberry,
    TaskCategory.errands => palette.paperBackground,
    TaskCategory.rest => palette.accentSage,
  };

  static TaskCategory fromStorage(String? value) {
    return TaskCategory.values.firstWhere(
      (c) => c.storageValue == value,
      orElse: () => TaskCategory.focus,
    );
  }
}

/// Mental/physical energy needed for a task, used by AI scheduling in Phase 4.
enum TaskEnergy {
  low(label: 'Low'),
  medium(label: 'Medium'),
  high(label: 'High');

  const TaskEnergy({required this.label});

  final String label;

  static TaskEnergy fromStorage(String? value) {
    return TaskEnergy.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskEnergy.medium,
    );
  }
}

/// Lifecycle state aligned with `public.tasks.status` check constraints.
enum TaskStatus {
  inbox,
  scheduled,
  completed,
  skipped;

  static TaskStatus fromStorage(String? value) {
    return TaskStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => TaskStatus.inbox,
    );
  }
}

/// Domain model representing a row in `public.tasks`.
@immutable
class TaskItem {
  const TaskItem({
    required this.id,
    required this.userId,
    required this.title,
    this.notes,
    this.category = TaskCategory.focus,
    this.priority = 2,
    this.energyRequired = TaskEnergy.medium,
    this.estimatedMinutes = 30,
    this.scheduledStart,
    this.scheduledEnd,
    this.dueAt,
    this.status = TaskStatus.inbox,
    this.isAiSuggested = false,
  });

  final String id;
  final String userId;
  final String title;
  final String? notes;
  final TaskCategory category;
  final int priority;
  final TaskEnergy energyRequired;
  final int estimatedMinutes;
  final DateTime? scheduledStart;
  final DateTime? scheduledEnd;
  final DateTime? dueAt;
  final TaskStatus status;
  final bool isAiSuggested;

  bool get isCompleted => status == TaskStatus.completed;

  bool isScheduledForDate(DateTime date) {
    final start = scheduledStart;
    if (start == null) return false;
    final localStart = start.toLocal();
    return localStart.year == date.year &&
        localStart.month == date.month &&
        localStart.day == date.day;
  }

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      notes: json['notes'] as String?,
      category: TaskCategory.fromStorage(json['category'] as String?),
      priority: (json['priority'] as int?) ?? 2,
      energyRequired: TaskEnergy.fromStorage(
        json['energy_required'] as String?,
      ),
      estimatedMinutes: (json['estimated_minutes'] as int?) ?? 30,
      scheduledStart: json['scheduled_start'] != null
          ? DateTime.parse(json['scheduled_start'] as String)
          : null,
      scheduledEnd: json['scheduled_end'] != null
          ? DateTime.parse(json['scheduled_end'] as String)
          : null,
      dueAt: json['due_at'] != null
          ? DateTime.parse(json['due_at'] as String)
          : null,
      status: TaskStatus.fromStorage(json['status'] as String?),
      isAiSuggested: (json['is_ai_suggested'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    return {
      if (includeId) 'id': id,
      'user_id': userId,
      'title': title,
      'notes': notes,
      'category': category.storageValue,
      'priority': priority,
      'energy_required': energyRequired.name,
      'estimated_minutes': estimatedMinutes,
      'scheduled_start': scheduledStart?.toUtc().toIso8601String(),
      'scheduled_end': scheduledEnd?.toUtc().toIso8601String(),
      'due_at': dueAt?.toUtc().toIso8601String(),
      'status': status.name,
      'is_ai_suggested': isAiSuggested,
    };
  }

  TaskItem copyWith({
    String? id,
    String? userId,
    String? title,
    String? notes,
    bool clearNotes = false,
    TaskCategory? category,
    int? priority,
    TaskEnergy? energyRequired,
    int? estimatedMinutes,
    DateTime? scheduledStart,
    DateTime? scheduledEnd,
    bool clearSchedule = false,
    DateTime? dueAt,
    TaskStatus? status,
    bool? isAiSuggested,
  }) {
    return TaskItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      notes: clearNotes ? null : (notes ?? this.notes),
      category: category ?? this.category,
      priority: priority ?? this.priority,
      energyRequired: energyRequired ?? this.energyRequired,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      scheduledStart: clearSchedule
          ? null
          : (scheduledStart ?? this.scheduledStart),
      scheduledEnd: clearSchedule ? null : (scheduledEnd ?? this.scheduledEnd),
      dueAt: dueAt ?? this.dueAt,
      status: status ?? this.status,
      isAiSuggested: isAiSuggested ?? this.isAiSuggested,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TaskItem &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            userId == other.userId &&
            title == other.title &&
            notes == other.notes &&
            category == other.category &&
            priority == other.priority &&
            energyRequired == other.energyRequired &&
            estimatedMinutes == other.estimatedMinutes &&
            scheduledStart == other.scheduledStart &&
            scheduledEnd == other.scheduledEnd &&
            dueAt == other.dueAt &&
            status == other.status &&
            isAiSuggested == other.isAiSuggested;
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    title,
    notes,
    category,
    priority,
    energyRequired,
    estimatedMinutes,
    scheduledStart,
    scheduledEnd,
    dueAt,
    status,
    isAiSuggested,
  );
}

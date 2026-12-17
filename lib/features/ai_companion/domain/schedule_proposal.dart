import 'package:flutter/foundation.dart';

@immutable
class ScheduleChange {
  const ScheduleChange({
    required this.taskId,
    required this.scheduledStart,
    required this.scheduledEnd,
    required this.reason,
  });

  final String taskId;
  final DateTime scheduledStart;
  final DateTime scheduledEnd;
  final String reason;

  factory ScheduleChange.fromJson(Map<String, dynamic> json) {
    return ScheduleChange(
      taskId: json['task_id'] as String,
      scheduledStart: DateTime.parse(json['scheduled_start'] as String),
      scheduledEnd: DateTime.parse(json['scheduled_end'] as String),
      reason: json['reason'] as String,
    );
  }
}

@immutable
class ScheduleProposal {
  const ScheduleProposal({
    required this.summary,
    required this.changes,
    this.messageId,
  });

  final String summary;
  final List<ScheduleChange> changes;
  final String? messageId;

  factory ScheduleProposal.fromJson(Map<String, dynamic> json) {
    final rawChanges = json['changes'] as List<dynamic>? ?? const [];
    return ScheduleProposal(
      summary: json['summary'] as String? ?? '',
      changes: rawChanges
          .whereType<Map<String, dynamic>>()
          .map(ScheduleChange.fromJson)
          .toList(),
      messageId: json['message_id'] as String?,
    );
  }
}

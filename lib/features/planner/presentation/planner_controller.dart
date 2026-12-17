import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/features/auth/presentation/auth_controller.dart';
import 'package:matcha_and_strawberry/features/planner/data/task_repository.dart';
import 'package:matcha_and_strawberry/features/planner/domain/task_item.dart';
import 'package:matcha_and_strawberry/core/services/notification_service.dart';

DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

/// Tracks which calendar day is currently displayed on the Today notebook.
class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => _dateOnly(DateTime.now());

  void previousDay() => state = state.subtract(const Duration(days: 1));
  void nextDay() => state = state.add(const Duration(days: 1));
  void goToToday() => state = _dateOnly(DateTime.now());
  void setDate(DateTime date) => state = _dateOnly(date);
}

final selectedDateProvider = NotifierProvider<SelectedDateNotifier, DateTime>(
  SelectedDateNotifier.new,
);

/// Manages loading and mutating the signed-in user's tasks.
class PlannerController extends AsyncNotifier<List<TaskItem>> {
  @override
  Future<List<TaskItem>> build() async {
    final session = await ref.watch(sessionControllerProvider.future);
    final userId = session.account?.id;
    if (userId == null) return const [];

    final tasks = await ref.watch(taskRepositoryProvider).fetchTasks(userId);
    await _syncReminders(tasks);
    return tasks;
  }

  Future<void> refresh() async {
    final userId = ref.read(sessionControllerProvider).value?.account?.id;
    if (userId == null) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final tasks = await ref.read(taskRepositoryProvider).fetchTasks(userId);
      await _syncReminders(tasks);
      return tasks;
    });
  }

  Future<void> createTask({
    required String title,
    String? notes,
    TaskCategory category = TaskCategory.focus,
    int priority = 2,
    TaskEnergy energyRequired = TaskEnergy.medium,
    int estimatedMinutes = 30,
    DateTime? scheduledStart,
  }) async {
    final userId = ref.read(sessionControllerProvider).value?.account?.id;
    if (userId == null) return;

    final scheduledEnd = scheduledStart?.add(
      Duration(minutes: estimatedMinutes),
    );
    final draft = TaskItem(
      id: '',
      userId: userId,
      title: title.trim(),
      notes: (notes?.trim().isEmpty ?? true) ? null : notes!.trim(),
      category: category,
      priority: priority,
      energyRequired: energyRequired,
      estimatedMinutes: estimatedMinutes,
      scheduledStart: scheduledStart,
      scheduledEnd: scheduledEnd,
      status: scheduledStart == null ? TaskStatus.inbox : TaskStatus.scheduled,
    );

    final created = await ref.read(taskRepositoryProvider).createTask(draft);
    final current = state.value ?? const [];
    state = AsyncData([created, ...current]);
    await _syncReminder(created);
  }

  Future<void> updateTask(TaskItem updated) async {
    final saved = await ref.read(taskRepositoryProvider).updateTask(updated);
    final current = state.value ?? const [];
    state = AsyncData([
      for (final item in current) item.id == saved.id ? saved : item,
    ]);
    await _syncReminder(saved);
  }

  Future<void> scheduleTask(TaskItem task, DateTime start) async {
    final end = start.add(Duration(minutes: task.estimatedMinutes));
    await updateTask(
      task.copyWith(
        scheduledStart: start,
        scheduledEnd: end,
        status: TaskStatus.scheduled,
      ),
    );
  }

  Future<void> moveToInbox(TaskItem task) async {
    await updateTask(
      task.copyWith(clearSchedule: true, status: TaskStatus.inbox),
    );
  }

  Future<void> toggleCompleted(TaskItem task) async {
    final nextStatus = task.isCompleted
        ? (task.scheduledStart != null
              ? TaskStatus.scheduled
              : TaskStatus.inbox)
        : TaskStatus.completed;
    await updateTask(task.copyWith(status: nextStatus));
  }

  Future<void> deleteTask(String taskId) async {
    await ref.read(taskRepositoryProvider).deleteTask(taskId);
    final current = state.value ?? const [];
    state = AsyncData(current.where((item) => item.id != taskId).toList());
    await ref.read(notificationServiceProvider).cancelTaskReminder(taskId);
  }

  Future<void> _syncReminder(TaskItem task) async {
    final notifications = ref.read(notificationServiceProvider);
    if (task.status != TaskStatus.scheduled ||
        task.scheduledStart == null ||
        task.isCompleted) {
      await notifications.cancelTaskReminder(task.id);
      return;
    }
    await notifications.scheduleTaskReminder(
      taskId: task.id,
      title: task.title,
      scheduledStart: task.scheduledStart!,
    );
  }

  Future<void> _syncReminders(List<TaskItem> tasks) async {
    for (final task in tasks) {
      await _syncReminder(task);
    }
  }
}

final plannerControllerProvider =
    AsyncNotifierProvider<PlannerController, List<TaskItem>>(
      PlannerController.new,
    );

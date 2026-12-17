import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/core/services/supabase_provider.dart';
import 'package:matcha_and_strawberry/features/planner/domain/task_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Contract for creating, reading, updating, and deleting planner tasks.
abstract interface class TaskRepository {
  Future<List<TaskItem>> fetchTasks(String userId);
  Future<TaskItem> createTask(TaskItem task);
  Future<TaskItem> updateTask(TaskItem task);
  Future<void> deleteTask(String taskId);
}

/// Live PostgreSQL-backed task repository via Supabase PostgREST.
class SupabaseTaskRepository implements TaskRepository {
  const SupabaseTaskRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<TaskItem>> fetchTasks(String userId) async {
    final rows = await _client
        .from('tasks')
        .select()
        .eq('user_id', userId)
        .order('scheduled_start', ascending: true, nullsFirst: false)
        .order('created_at', ascending: false);

    return rows.map(TaskItem.fromJson).toList();
  }

  @override
  Future<TaskItem> createTask(TaskItem task) async {
    final row = await _client
        .from('tasks')
        .insert(task.toJson(includeId: false))
        .select()
        .single();

    return TaskItem.fromJson(row);
  }

  @override
  Future<TaskItem> updateTask(TaskItem task) async {
    final row = await _client
        .from('tasks')
        .update(task.toJson(includeId: false))
        .eq('id', task.id)
        .select()
        .single();

    return TaskItem.fromJson(row);
  }

  @override
  Future<void> deleteTask(String taskId) async {
    await _client.from('tasks').delete().eq('id', taskId);
  }
}

/// Offline preview task repository used when Supabase isn't configured or in tests.
class InMemoryTaskRepository implements TaskRepository {
  InMemoryTaskRepository({bool seedStarterTasks = true}) {
    if (seedStarterTasks) {
      final now = DateTime.now();
      final morningStart = DateTime(now.year, now.month, now.day, 9, 30);
      _tasks.addAll([
        TaskItem(
          id: 'seed-1',
          userId: 'preview-user',
          title: 'Brew matcha & plan gentle priorities',
          notes: 'Start slowly with a warm cup before deep work.',
          category: TaskCategory.selfCare,
          priority: 2,
          energyRequired: TaskEnergy.low,
          estimatedMinutes: 30,
          scheduledStart: morningStart,
          scheduledEnd: morningStart.add(const Duration(minutes: 30)),
          status: TaskStatus.scheduled,
        ),
        const TaskItem(
          id: 'seed-2',
          userId: 'preview-user',
          title: 'Review study notes & sketch UI sprites',
          category: TaskCategory.study,
          priority: 3,
          energyRequired: TaskEnergy.high,
          estimatedMinutes: 45,
          status: TaskStatus.inbox,
        ),
      ]);
    }
  }

  final List<TaskItem> _tasks = [];
  int _counter = 10;

  @override
  Future<List<TaskItem>> fetchTasks(String userId) async {
    return _tasks.where((t) => t.userId == userId).toList();
  }

  @override
  Future<TaskItem> createTask(TaskItem task) async {
    _counter += 1;
    final created = task.copyWith(id: 'local-$_counter');
    _tasks.insert(0, created);
    return created;
  }

  @override
  Future<TaskItem> updateTask(TaskItem task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
    return task;
  }

  @override
  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((t) => t.id == taskId);
  }
}

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return InMemoryTaskRepository();
  }
  return SupabaseTaskRepository(client);
});

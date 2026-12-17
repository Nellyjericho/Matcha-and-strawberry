import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/core/services/supabase_provider.dart';
import 'package:matcha_and_strawberry/features/wellness/domain/habit_item.dart';
import 'package:matcha_and_strawberry/features/wellness/domain/wellness_checkin.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Contract for daily wellness check-ins and gentle habit tracking.
abstract interface class WellnessRepository {
  Future<WellnessCheckin?> fetchCheckinForDate(String userId, DateTime date);
  Future<WellnessCheckin> upsertCheckin(WellnessCheckin checkin);

  Future<List<HabitItem>> fetchActiveHabits(String userId);
  Future<HabitItem> createHabit(HabitItem habit);
  Future<void> deleteHabit(String habitId);

  Future<Set<String>> fetchCompletedHabitIds(String userId, DateTime date);
  Future<void> setHabitCompleted({
    required String habitId,
    required String userId,
    required DateTime date,
    required bool completed,
  });
}

/// Live PostgreSQL-backed wellness repository via Supabase PostgREST.
class SupabaseWellnessRepository implements WellnessRepository {
  const SupabaseWellnessRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<WellnessCheckin?> fetchCheckinForDate(
    String userId,
    DateTime date,
  ) async {
    final row = await _client
        .from('wellness_checkins')
        .select()
        .eq('user_id', userId)
        .eq('checkin_date', formatSqlDate(date))
        .maybeSingle();

    if (row == null) return null;
    return WellnessCheckin.fromJson(row);
  }

  @override
  Future<WellnessCheckin> upsertCheckin(WellnessCheckin checkin) async {
    final row = await _client
        .from('wellness_checkins')
        .upsert(
          checkin.toJson(includeId: false),
          onConflict: 'user_id,checkin_date',
        )
        .select()
        .single();

    return WellnessCheckin.fromJson(row);
  }

  @override
  Future<List<HabitItem>> fetchActiveHabits(String userId) async {
    final rows = await _client
        .from('habits')
        .select()
        .eq('user_id', userId)
        .eq('is_active', true)
        .order('created_at', ascending: true);

    return rows.map(HabitItem.fromJson).toList();
  }

  @override
  Future<HabitItem> createHabit(HabitItem habit) async {
    final row = await _client
        .from('habits')
        .insert(habit.toJson(includeId: false))
        .select()
        .single();

    return HabitItem.fromJson(row);
  }

  @override
  Future<void> deleteHabit(String habitId) async {
    await _client.from('habits').delete().eq('id', habitId);
  }

  @override
  Future<Set<String>> fetchCompletedHabitIds(
    String userId,
    DateTime date,
  ) async {
    final rows = await _client
        .from('habit_logs')
        .select('habit_id')
        .eq('user_id', userId)
        .eq('completed_date', formatSqlDate(date));

    return rows.map((row) => row['habit_id'] as String).toSet();
  }

  @override
  Future<void> setHabitCompleted({
    required String habitId,
    required String userId,
    required DateTime date,
    required bool completed,
  }) async {
    final sqlDate = formatSqlDate(date);
    if (completed) {
      await _client.from('habit_logs').upsert({
        'habit_id': habitId,
        'user_id': userId,
        'completed_date': sqlDate,
      }, onConflict: 'habit_id,completed_date');
    } else {
      await _client
          .from('habit_logs')
          .delete()
          .eq('habit_id', habitId)
          .eq('completed_date', sqlDate);
    }
  }
}

/// Offline preview wellness repository used when Supabase isn't configured.
class InMemoryWellnessRepository implements WellnessRepository {
  InMemoryWellnessRepository({bool seedStarterData = true}) {
    if (seedStarterData) {
      final today = DateTime.now();
      final todayKey = 'preview-user:${formatSqlDate(today)}';
      _checkins[todayKey] = WellnessCheckin(
        id: 'checkin-seed-1',
        userId: 'preview-user',
        checkinDate: DateTime(today.year, today.month, today.day),
        moodLevel: 4,
        moodTag: MoodTag.cozy,
        energyLevel: 4,
        hydrationCups: 3,
        sleepHours: 7.5,
      );

      _habits.addAll(const [
        HabitItem(
          id: 'habit-1',
          userId: 'preview-user',
          title: 'Morning Matcha Cup',
          iconKey: HabitIconKey.matchaCup,
          targetTimeOfDay: HabitTimeOfDay.morning,
        ),
        HabitItem(
          id: 'habit-2',
          userId: 'preview-user',
          title: 'Midday Screen Stretch',
          iconKey: HabitIconKey.stretch,
          targetTimeOfDay: HabitTimeOfDay.afternoon,
        ),
        HabitItem(
          id: 'habit-3',
          userId: 'preview-user',
          title: 'Evening Wind-Down Journal',
          iconKey: HabitIconKey.book,
          targetTimeOfDay: HabitTimeOfDay.evening,
        ),
      ]);

      _completedByDate[todayKey] = {'habit-1'};
    }
  }

  final Map<String, WellnessCheckin> _checkins = {};
  final List<HabitItem> _habits = [];
  final Map<String, Set<String>> _completedByDate = {};
  int _counter = 10;

  String _dateKey(String userId, DateTime date) =>
      '$userId:${formatSqlDate(date)}';

  @override
  Future<WellnessCheckin?> fetchCheckinForDate(
    String userId,
    DateTime date,
  ) async {
    return _checkins[_dateKey(userId, date)];
  }

  @override
  Future<WellnessCheckin> upsertCheckin(WellnessCheckin checkin) async {
    final key = _dateKey(checkin.userId, checkin.checkinDate);
    final saved = checkin.id.isEmpty
        ? checkin.copyWith(id: 'local-checkin-${++_counter}')
        : checkin;
    _checkins[key] = saved;
    return saved;
  }

  @override
  Future<List<HabitItem>> fetchActiveHabits(String userId) async {
    return _habits.where((h) => h.userId == userId && h.isActive).toList();
  }

  @override
  Future<HabitItem> createHabit(HabitItem habit) async {
    final created = habit.copyWith(id: 'local-habit-${++_counter}');
    _habits.add(created);
    return created;
  }

  @override
  Future<void> deleteHabit(String habitId) async {
    _habits.removeWhere((h) => h.id == habitId);
  }

  @override
  Future<Set<String>> fetchCompletedHabitIds(
    String userId,
    DateTime date,
  ) async {
    return {...?_completedByDate[_dateKey(userId, date)]};
  }

  @override
  Future<void> setHabitCompleted({
    required String habitId,
    required String userId,
    required DateTime date,
    required bool completed,
  }) async {
    final key = _dateKey(userId, date);
    final current = _completedByDate.putIfAbsent(key, () => <String>{});
    if (completed) {
      current.add(habitId);
    } else {
      current.remove(habitId);
    }
  }
}

final wellnessRepositoryProvider = Provider<WellnessRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return InMemoryWellnessRepository();
  }
  return SupabaseWellnessRepository(client);
});

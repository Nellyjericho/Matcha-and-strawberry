import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/features/auth/presentation/auth_controller.dart';
import 'package:matcha_and_strawberry/features/planner/presentation/planner_controller.dart';
import 'package:matcha_and_strawberry/features/wellness/data/wellness_repository.dart';
import 'package:matcha_and_strawberry/features/wellness/domain/habit_item.dart';
import 'package:matcha_and_strawberry/features/wellness/domain/wellness_checkin.dart';

/// Combined daily wellness state for check-ins, hydration, and rituals.
@immutable
class WellnessState {
  const WellnessState({
    required this.date,
    required this.checkin,
    required this.habits,
    required this.completedHabitIds,
  });

  final DateTime date;
  final WellnessCheckin checkin;
  final List<HabitItem> habits;
  final Set<String> completedHabitIds;

  int get completedHabitCount =>
      habits.where((h) => completedHabitIds.contains(h.id)).length;

  WellnessState copyWith({
    DateTime? date,
    WellnessCheckin? checkin,
    List<HabitItem>? habits,
    Set<String>? completedHabitIds,
  }) {
    return WellnessState(
      date: date ?? this.date,
      checkin: checkin ?? this.checkin,
      habits: habits ?? this.habits,
      completedHabitIds: completedHabitIds ?? this.completedHabitIds,
    );
  }
}

/// Manages daily mood/energy check-ins, hydration cups, and gentle habits.
class WellnessController extends AsyncNotifier<WellnessState> {
  @override
  Future<WellnessState> build() async {
    final session = await ref.watch(sessionControllerProvider.future);
    final selectedDate = ref.watch(selectedDateProvider);
    final userId = session.account?.id;

    if (userId == null) {
      return WellnessState(
        date: selectedDate,
        checkin: WellnessCheckin(id: '', userId: '', checkinDate: selectedDate),
        habits: const [],
        completedHabitIds: const {},
      );
    }

    final repo = ref.watch(wellnessRepositoryProvider);
    final results = await Future.wait([
      repo.fetchCheckinForDate(userId, selectedDate),
      repo.fetchActiveHabits(userId),
      repo.fetchCompletedHabitIds(userId, selectedDate),
    ]);

    final existingCheckin = results[0] as WellnessCheckin?;
    final habits = results[1] as List<HabitItem>;
    final completedIds = results[2] as Set<String>;

    return WellnessState(
      date: selectedDate,
      checkin:
          existingCheckin ??
          WellnessCheckin(id: '', userId: userId, checkinDate: selectedDate),
      habits: habits,
      completedHabitIds: completedIds,
    );
  }

  Future<void> _updateCheckin(WellnessCheckin nextCheckin) async {
    final current = state.value;
    if (current == null || nextCheckin.userId.isEmpty) return;

    state = AsyncData(current.copyWith(checkin: nextCheckin));
    final saved = await ref
        .read(wellnessRepositoryProvider)
        .upsertCheckin(nextCheckin);
    final latest = state.value;
    if (latest != null) {
      state = AsyncData(latest.copyWith(checkin: saved));
    }
  }

  Future<void> selectMoodTag(MoodTag tag) {
    final current = state.value?.checkin;
    if (current == null) return Future.value();
    return _updateCheckin(current.copyWith(moodTag: tag));
  }

  Future<void> setMoodLevel(int level) {
    final current = state.value?.checkin;
    if (current == null) return Future.value();
    return _updateCheckin(current.copyWith(moodLevel: level.clamp(1, 5)));
  }

  Future<void> setEnergyLevel(int level) {
    final current = state.value?.checkin;
    if (current == null) return Future.value();
    return _updateCheckin(current.copyWith(energyLevel: level.clamp(1, 5)));
  }

  Future<void> adjustHydration(int delta) {
    final current = state.value?.checkin;
    if (current == null) return Future.value();
    final nextCups = (current.hydrationCups + delta).clamp(0, 12);
    return _updateCheckin(current.copyWith(hydrationCups: nextCups));
  }

  Future<void> saveReflection({double? sleepHours, String? journalNote}) {
    final current = state.value?.checkin;
    if (current == null) return Future.value();
    final trimmedNote = journalNote?.trim();
    return _updateCheckin(
      current.copyWith(
        sleepHours: sleepHours,
        clearSleepHours: sleepHours == null,
        journalNote: (trimmedNote == null || trimmedNote.isEmpty)
            ? null
            : trimmedNote,
        clearJournalNote: trimmedNote == null || trimmedNote.isEmpty,
      ),
    );
  }

  Future<void> toggleHabit(HabitItem habit) async {
    final current = state.value;
    if (current == null || habit.userId.isEmpty) return;

    final nextCompleted = !current.completedHabitIds.contains(habit.id);
    final nextSet = {...current.completedHabitIds};
    if (nextCompleted) {
      nextSet.add(habit.id);
    } else {
      nextSet.remove(habit.id);
    }
    state = AsyncData(current.copyWith(completedHabitIds: nextSet));

    await ref
        .read(wellnessRepositoryProvider)
        .setHabitCompleted(
          habitId: habit.id,
          userId: habit.userId,
          date: current.date,
          completed: nextCompleted,
        );
  }

  Future<void> addHabit({
    required String title,
    required HabitIconKey iconKey,
    required HabitTimeOfDay timeOfDay,
  }) async {
    final current = state.value;
    final userId = ref.read(sessionControllerProvider).value?.account?.id;
    if (current == null || userId == null) return;

    final draft = HabitItem(
      id: '',
      userId: userId,
      title: title.trim(),
      iconKey: iconKey,
      targetTimeOfDay: timeOfDay,
    );
    final created = await ref
        .read(wellnessRepositoryProvider)
        .createHabit(draft);
    state = AsyncData(current.copyWith(habits: [...current.habits, created]));
  }

  Future<void> deleteHabit(String habitId) async {
    final current = state.value;
    if (current == null) return;

    await ref.read(wellnessRepositoryProvider).deleteHabit(habitId);
    final nextSet = {...current.completedHabitIds}..remove(habitId);
    state = AsyncData(
      current.copyWith(
        habits: current.habits.where((h) => h.id != habitId).toList(),
        completedHabitIds: nextSet,
      ),
    );
  }
}

final wellnessControllerProvider =
    AsyncNotifierProvider<WellnessController, WellnessState>(
      WellnessController.new,
    );

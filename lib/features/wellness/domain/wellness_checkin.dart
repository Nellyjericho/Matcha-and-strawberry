import 'package:flutter/material.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';

/// Formats a [DateTime] into PostgreSQL `date` (`YYYY-MM-DD`) using local date parts.
String formatSqlDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Mood tags aligned with `public.wellness_checkins.mood_tag` check constraint.
enum MoodTag {
  cozy(label: 'Cozy', icon: Icons.local_cafe_outlined),
  calm(label: 'Calm', icon: Icons.spa_outlined),
  sleepy(label: 'Sleepy', icon: Icons.bedtime_outlined),
  anxious(label: 'Anxious', icon: Icons.cloud_outlined),
  energized(label: 'Energized', icon: Icons.wb_sunny_outlined),
  happy(label: 'Happy', icon: Icons.sentiment_very_satisfied_outlined),
  grateful(label: 'Grateful', icon: Icons.favorite_border_rounded),
  excited(label: 'Excited', icon: Icons.celebration_outlined),
  hopeful(label: 'Hopeful', icon: Icons.lightbulb_outline_rounded),
  proud(label: 'Proud', icon: Icons.workspace_premium_outlined),
  content(label: 'Content', icon: Icons.sentiment_satisfied_alt_outlined),
  sad(label: 'Sad', icon: Icons.sentiment_dissatisfied_outlined),
  stressed(label: 'Stressed', icon: Icons.bolt_outlined),
  overwhelmed(label: 'Overwhelmed', icon: Icons.waves_outlined),
  frustrated(label: 'Frustrated', icon: Icons.mood_bad_outlined),
  lonely(label: 'Lonely', icon: Icons.person_outline_rounded),
  disappointed(label: 'Disappointed', icon: Icons.sentiment_neutral_outlined);

  const MoodTag({required this.label, required this.icon});

  final String label;
  final IconData icon;

  Color chipColor(AppPalette palette) => switch (this) {
    MoodTag.cozy => palette.accentStrawberry,
    MoodTag.calm => palette.cardMatcha,
    MoodTag.sleepy => palette.surfaceMist,
    MoodTag.anxious => palette.paperBackground,
    MoodTag.energized => palette.accentSage,
    MoodTag.happy ||
    MoodTag.excited ||
    MoodTag.proud => palette.accentStrawberry,
    MoodTag.grateful ||
    MoodTag.hopeful ||
    MoodTag.content => palette.cardMatcha,
    MoodTag.sad ||
    MoodTag.lonely ||
    MoodTag.disappointed => palette.surfaceMist,
    MoodTag.stressed ||
    MoodTag.overwhelmed ||
    MoodTag.frustrated => palette.accentStrawberry,
  };

  static MoodTag fromStorage(String? value) {
    return MoodTag.values.firstWhere(
      (m) => m.name == value,
      orElse: () => MoodTag.cozy,
    );
  }
}

/// Domain model representing a row in `public.wellness_checkins`.
@immutable
class WellnessCheckin {
  const WellnessCheckin({
    required this.id,
    required this.userId,
    required this.checkinDate,
    this.moodLevel = 3,
    this.moodTag = MoodTag.cozy,
    this.energyLevel = 3,
    this.hydrationCups = 0,
    this.sleepHours,
    this.journalNote,
  });

  final String id;
  final String userId;
  final DateTime checkinDate;
  final int moodLevel;
  final MoodTag moodTag;
  final int energyLevel;
  final int hydrationCups;
  final double? sleepHours;
  final String? journalNote;

  factory WellnessCheckin.fromJson(Map<String, dynamic> json) {
    final sleepRaw = json['sleep_hours'];
    return WellnessCheckin(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      checkinDate: DateTime.parse(json['checkin_date'] as String),
      moodLevel: (json['mood_level'] as int?) ?? 3,
      moodTag: MoodTag.fromStorage(json['mood_tag'] as String?),
      energyLevel: (json['energy_level'] as int?) ?? 3,
      hydrationCups: (json['hydration_cups'] as int?) ?? 0,
      sleepHours: sleepRaw is num ? sleepRaw.toDouble() : null,
      journalNote: json['journal_note'] as String?,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    return {
      if (includeId && id.isNotEmpty) 'id': id,
      'user_id': userId,
      'checkin_date': formatSqlDate(checkinDate),
      'mood_level': moodLevel,
      'mood_tag': moodTag.name,
      'energy_level': energyLevel,
      'hydration_cups': hydrationCups,
      'sleep_hours': sleepHours,
      'journal_note': journalNote,
    };
  }

  WellnessCheckin copyWith({
    String? id,
    String? userId,
    DateTime? checkinDate,
    int? moodLevel,
    MoodTag? moodTag,
    int? energyLevel,
    int? hydrationCups,
    double? sleepHours,
    bool clearSleepHours = false,
    String? journalNote,
    bool clearJournalNote = false,
  }) {
    return WellnessCheckin(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      checkinDate: checkinDate ?? this.checkinDate,
      moodLevel: moodLevel ?? this.moodLevel,
      moodTag: moodTag ?? this.moodTag,
      energyLevel: energyLevel ?? this.energyLevel,
      hydrationCups: hydrationCups ?? this.hydrationCups,
      sleepHours: clearSleepHours ? null : (sleepHours ?? this.sleepHours),
      journalNote: clearJournalNote ? null : (journalNote ?? this.journalNote),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WellnessCheckin &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            userId == other.userId &&
            formatSqlDate(checkinDate) == formatSqlDate(other.checkinDate) &&
            moodLevel == other.moodLevel &&
            moodTag == other.moodTag &&
            energyLevel == other.energyLevel &&
            hydrationCups == other.hydrationCups &&
            sleepHours == other.sleepHours &&
            journalNote == other.journalNote;
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    formatSqlDate(checkinDate),
    moodLevel,
    moodTag,
    energyLevel,
    hydrationCups,
    sleepHours,
    journalNote,
  );
}

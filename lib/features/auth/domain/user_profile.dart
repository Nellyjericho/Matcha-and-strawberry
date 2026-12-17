import 'package:flutter/foundation.dart';
import 'package:matcha_and_strawberry/core/widgets/mascot_avatar.dart';

/// Represents when the user naturally feels most focused during the day.
enum EnergyChronotype {
  morning(label: 'Morning Peak', hint: 'Best focus before noon'),
  afternoon(
    label: 'Afternoon Steady',
    hint: 'Peak energy midday to late afternoon',
  ),
  night(label: 'Cozy Night Owl', hint: 'Creative energy in the evening');

  const EnergyChronotype({required this.label, required this.hint});

  final String label;
  final String hint;

  static EnergyChronotype fromStorage(String? value) {
    return switch (value) {
      'afternoon' => EnergyChronotype.afternoon,
      'night' => EnergyChronotype.night,
      _ => EnergyChronotype.morning,
    };
  }
}

/// Domain model representing a row in the `public.profiles` table.
@immutable
class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    this.companionMascot = MascotKind.matcha,
    this.preferredWakeTime = '07:30',
    this.preferredSleepTime = '23:00',
    this.energyChronotype = EnergyChronotype.morning,
    this.ttsEnabled = true,
    this.onboardingCompleted = false,
    this.timezone = 'UTC',
  });

  final String id;
  final String displayName;
  final MascotKind companionMascot;
  final String preferredWakeTime;
  final String preferredSleepTime;
  final EnergyChronotype energyChronotype;
  final bool ttsEnabled;
  final bool onboardingCompleted;
  final String timezone;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      displayName: (json['display_name'] as String?) ?? '',
      companionMascot: json['companion_mascot'] == 'strawberry'
          ? MascotKind.strawberry
          : MascotKind.matcha,
      preferredWakeTime: (json['preferred_wake_time'] as String?) ?? '07:30',
      preferredSleepTime: (json['preferred_sleep_time'] as String?) ?? '23:00',
      energyChronotype: EnergyChronotype.fromStorage(
        json['energy_chronotype'] as String?,
      ),
      ttsEnabled: (json['tts_enabled'] as bool?) ?? true,
      onboardingCompleted: (json['onboarding_completed'] as bool?) ?? false,
      timezone: (json['timezone'] as String?) ?? 'UTC',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'display_name': displayName,
      'companion_mascot': companionMascot.name,
      'preferred_wake_time': preferredWakeTime,
      'preferred_sleep_time': preferredSleepTime,
      'energy_chronotype': energyChronotype.name,
      'tts_enabled': ttsEnabled,
      'onboarding_completed': onboardingCompleted,
      'timezone': timezone,
    };
  }

  UserProfile copyWith({
    String? id,
    String? displayName,
    MascotKind? companionMascot,
    String? preferredWakeTime,
    String? preferredSleepTime,
    EnergyChronotype? energyChronotype,
    bool? ttsEnabled,
    bool? onboardingCompleted,
    String? timezone,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      companionMascot: companionMascot ?? this.companionMascot,
      preferredWakeTime: preferredWakeTime ?? this.preferredWakeTime,
      preferredSleepTime: preferredSleepTime ?? this.preferredSleepTime,
      energyChronotype: energyChronotype ?? this.energyChronotype,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      timezone: timezone ?? this.timezone,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UserProfile &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            displayName == other.displayName &&
            companionMascot == other.companionMascot &&
            preferredWakeTime == other.preferredWakeTime &&
            preferredSleepTime == other.preferredSleepTime &&
            energyChronotype == other.energyChronotype &&
            ttsEnabled == other.ttsEnabled &&
            onboardingCompleted == other.onboardingCompleted &&
            timezone == other.timezone;
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    companionMascot,
    preferredWakeTime,
    preferredSleepTime,
    energyChronotype,
    ttsEnabled,
    onboardingCompleted,
    timezone,
  );
}

import 'package:flutter/material.dart';

/// Preferred time-of-day bucket aligned with `public.habits.target_time_of_day`.
enum HabitTimeOfDay {
  morning(label: 'Morning'),
  afternoon(label: 'Afternoon'),
  evening(label: 'Evening'),
  anytime(label: 'Anytime');

  const HabitTimeOfDay({required this.label});

  final String label;

  static HabitTimeOfDay fromStorage(String? value) {
    return HabitTimeOfDay.values.firstWhere(
      (t) => t.name == value,
      orElse: () => HabitTimeOfDay.anytime,
    );
  }
}

/// Icon keys stored in `public.habits.icon_key` (swap for custom pixel sprites later).
enum HabitIconKey {
  matchaCup(
    storageValue: 'matcha_cup',
    label: 'Tea',
    icon: Icons.local_cafe_outlined,
  ),
  strawberry(
    storageValue: 'strawberry',
    label: 'Treat',
    icon: Icons.favorite_outline,
  ),
  waterDrop(
    storageValue: 'water_drop',
    label: 'Water',
    icon: Icons.water_drop_outlined,
  ),
  stretch(
    storageValue: 'stretch',
    label: 'Stretch',
    icon: Icons.self_improvement_outlined,
  ),
  moon(storageValue: 'moon', label: 'Rest', icon: Icons.bedtime_outlined),
  book(storageValue: 'book', label: 'Journal', icon: Icons.menu_book_outlined);

  const HabitIconKey({
    required this.storageValue,
    required this.label,
    required this.icon,
  });

  final String storageValue;
  final String label;
  final IconData icon;

  static HabitIconKey fromStorage(String? value) {
    return HabitIconKey.values.firstWhere(
      (k) => k.storageValue == value,
      orElse: () => HabitIconKey.matchaCup,
    );
  }
}

/// Domain model representing a row in `public.habits`.
@immutable
class HabitItem {
  const HabitItem({
    required this.id,
    required this.userId,
    required this.title,
    this.iconKey = HabitIconKey.matchaCup,
    this.targetTimeOfDay = HabitTimeOfDay.anytime,
    this.isActive = true,
  });

  final String id;
  final String userId;
  final String title;
  final HabitIconKey iconKey;
  final HabitTimeOfDay targetTimeOfDay;
  final bool isActive;

  factory HabitItem.fromJson(Map<String, dynamic> json) {
    return HabitItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      iconKey: HabitIconKey.fromStorage(json['icon_key'] as String?),
      targetTimeOfDay: HabitTimeOfDay.fromStorage(
        json['target_time_of_day'] as String?,
      ),
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson({bool includeId = true}) {
    return {
      if (includeId && id.isNotEmpty) 'id': id,
      'user_id': userId,
      'title': title,
      'icon_key': iconKey.storageValue,
      'target_time_of_day': targetTimeOfDay.name,
      'is_active': isActive,
    };
  }

  HabitItem copyWith({
    String? id,
    String? userId,
    String? title,
    HabitIconKey? iconKey,
    HabitTimeOfDay? targetTimeOfDay,
    bool? isActive,
  }) {
    return HabitItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      iconKey: iconKey ?? this.iconKey,
      targetTimeOfDay: targetTimeOfDay ?? this.targetTimeOfDay,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HabitItem &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            userId == other.userId &&
            title == other.title &&
            iconKey == other.iconKey &&
            targetTimeOfDay == other.targetTimeOfDay &&
            isActive == other.isActive;
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, title, iconKey, targetTimeOfDay, isActive);
}

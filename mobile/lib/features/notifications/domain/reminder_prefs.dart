import 'dart:convert';

import '../../prayer/domain/prayer_models.dart';

// Allowed "before prayer" offsets, in minutes.
const beforeMinuteOptions = [5, 10, 15, 30];

// What the user asked for. Everything is OFF until they opt in.
class ReminderPrefs {
  const ReminderPrefs({
    this.prayers = const {},
    this.atTime = true,
    this.before = false,
    this.beforeMinutes = 10,
    this.silent = false,
    this.jumuah = false,
    this.dailyRefresh = false,
    this.dailyRefreshMinutes = 9 * 60,
    this.refreshRequired = false,
    this.sahur = false,
    this.iftar = false,
  });

  // Prayers that have reminders turned on.
  final Set<Prayer> prayers;

  // For those prayers: a reminder at the prayer time and/or shortly before.
  final bool atTime;
  final bool before;
  final int beforeMinutes;

  // Silent delivery (no sound) instead of the default sound.
  final bool silent;

  // Friday reminder before Dhuhr (Jumu'ah).
  final bool jumuah;

  // "Open the app" reminder every day at this time (minutes after midnight).
  final bool dailyRefresh;
  final int dailyRefreshMinutes;

  // Warn shortly before the cached timetable runs out.
  final bool refreshRequired;

  // Ramadan only: shortly before Sahur ends, and at Iftar (Maghrib).
  final bool sahur;
  final bool iftar;

  bool get anyEnabled =>
      prayers.isNotEmpty ||
      jumuah ||
      dailyRefresh ||
      refreshRequired ||
      sahur ||
      iftar;

  ReminderPrefs copyWith({
    Set<Prayer>? prayers,
    bool? atTime,
    bool? before,
    int? beforeMinutes,
    bool? silent,
    bool? jumuah,
    bool? dailyRefresh,
    int? dailyRefreshMinutes,
    bool? refreshRequired,
    bool? sahur,
    bool? iftar,
  }) {
    return ReminderPrefs(
      prayers: prayers ?? this.prayers,
      atTime: atTime ?? this.atTime,
      before: before ?? this.before,
      beforeMinutes: beforeMinutes ?? this.beforeMinutes,
      silent: silent ?? this.silent,
      jumuah: jumuah ?? this.jumuah,
      dailyRefresh: dailyRefresh ?? this.dailyRefresh,
      dailyRefreshMinutes: dailyRefreshMinutes ?? this.dailyRefreshMinutes,
      refreshRequired: refreshRequired ?? this.refreshRequired,
      sahur: sahur ?? this.sahur,
      iftar: iftar ?? this.iftar,
    );
  }

  String toJson() => jsonEncode({
    'prayers': [for (final p in prayers) p.name],
    'at_time': atTime,
    'before': before,
    'before_minutes': beforeMinutes,
    'silent': silent,
    'jumuah': jumuah,
    'daily_refresh': dailyRefresh,
    'daily_refresh_minutes': dailyRefreshMinutes,
    'refresh_required': refreshRequired,
    'sahur': sahur,
    'iftar': iftar,
  });

  // Reads saved text. Anything unreadable falls back to the safe default
  // (everything off) instead of crashing or guessing.
  factory ReminderPrefs.fromJson(String? text) {
    if (text == null) return const ReminderPrefs();
    try {
      final map = jsonDecode(text) as Map<String, dynamic>;
      final minutes = map['before_minutes'];
      final daily = map['daily_refresh_minutes'];
      return ReminderPrefs(
        prayers: {
          for (final name in (map['prayers'] as List? ?? const []))
            for (final p in Prayer.values)
              if (p.name == name) p,
        },
        atTime: map['at_time'] as bool? ?? true,
        before: map['before'] as bool? ?? false,
        beforeMinutes: beforeMinuteOptions.contains(minutes) ? minutes : 10,
        silent: map['silent'] as bool? ?? false,
        jumuah: map['jumuah'] as bool? ?? false,
        dailyRefresh: map['daily_refresh'] as bool? ?? false,
        dailyRefreshMinutes: daily is int && daily >= 0 && daily < 1440
            ? daily
            : 9 * 60,
        refreshRequired: map['refresh_required'] as bool? ?? false,
        sahur: map['sahur'] as bool? ?? false,
        iftar: map['iftar'] as bool? ?? false,
      );
    } on Object {
      return const ReminderPrefs();
    }
  }
}

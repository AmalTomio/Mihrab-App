import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/hijri_calendar.dart';

// Offline cache of calculated Hijri months, one JSON string per month.
// Only the newest [maxMonths] are kept.
class HijriCalendarLocalDataSource {
  const HijriCalendarLocalDataSource(this._prefs);

  static const maxMonths = 24;
  static const _indexKey = 'hijri_calendar_v1_index';

  final SharedPreferencesAsync _prefs;

  static String _key(int year, int month) =>
      'hijri_calendar_v1_$year-${month.toString().padLeft(2, '0')}';

  // A damaged or unexpected cache entry counts as "not cached".
  Future<HijriCalendarMonth?> read(int year, int month) async {
    try {
      final text = await _prefs.getString(_key(year, month));
      if (text == null) return null;
      return HijriCalendarMonth.parse(
        Map<String, Object?>.from(jsonDecode(text) as Map),
        year: year,
        month: month,
      );
    } on Object {
      return null;
    }
  }

  Future<void> save(HijriCalendarMonth data) async {
    final key = _key(data.year, data.month);
    await _prefs.setString(key, jsonEncode(data.toJson()));
    // Oldest first; re-saving a month moves it to the end.
    final index = (await _readIndex())..remove(key);
    index.add(key);
    while (index.length > maxMonths) {
      await _prefs.remove(index.removeAt(0));
    }
    await _prefs.setString(_indexKey, jsonEncode(index));
  }

  Future<List<String>> _readIndex() async {
    try {
      final text = await _prefs.getString(_indexKey);
      if (text == null) return [];
      return (jsonDecode(text) as List).cast<String>().toList();
    } on Object {
      return [];
    }
  }
}

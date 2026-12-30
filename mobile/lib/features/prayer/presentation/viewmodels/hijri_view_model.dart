import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/hijri_calendar_repository.dart';
import '../../domain/calendar_date.dart';
import '../../domain/hijri_calendar.dart';
import '../../domain/prayer_models.dart';
import 'prayer_schedule_view_model.dart';

// A Hijri date to DISPLAY, with its honesty label. Only [official] dates may
// be used for religious decisions; the reminder and fasting code never reads
// this provider, they read the timetable's day.hijri directly.
class DisplayHijri {
  const DisplayHijri(this.date, {required this.official});

  final HijriDate date;
  final bool official;
}

// One calculated month, fetched only when something watches it.
final hijriCalendarMonthProvider = FutureProvider.autoDispose
    .family<HijriCalendarMonth?, (int, int)>(
      (ref, key) =>
          ref.watch(hijriCalendarRepositoryProvider).month(key.$1, key.$2),
    );

// The official Hijri date of [date] wins. The calculated month is only
// requested (and shown) when no official date exists for that day.
final displayHijriProvider = Provider.autoDispose
    .family<DisplayHijri?, CalendarDate>((ref, date) {
      final loaded = ref.watch(prayerScheduleViewModelProvider).value;
      // Wait for the official schedule, so a calculated date never flashes first.
      if (loaded == null) return null;
      final schedule = loaded.schedule;
      final official = schedule?.dayFor(date)?.hijri;
      if (official != null) return DisplayHijri(official, official: true);
      final month = ref
          .watch(hijriCalendarMonthProvider((date.year, date.month)))
          .value;
      final calculated = month?.days[date];
      return calculated == null
          ? null
          : DisplayHijri(calculated, official: false);
    });

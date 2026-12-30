import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/hijri_calendar.dart';
import '../datasources/hijri_calendar_remote_data_source.dart';
import '../local/hijri_calendar_local_data_source.dart';

final hijriCalendarRepositoryProvider = Provider<HijriCalendarRepository>(
  (ref) => HijriCalendarRepository(
    local: HijriCalendarLocalDataSource(SharedPreferencesAsync()),
    remote: ref.watch(hijriCalendarRemoteDataSourceProvider),
  ),
);

// Cache first, network only on a cache miss. Null means "unavailable".
class HijriCalendarRepository {
  const HijriCalendarRepository({required this.local, required this.remote});

  final HijriCalendarLocalDataSource local;
  final HijriCalendarRemoteDataSource remote;

  Future<HijriCalendarMonth?> month(int year, int month) async {
    final cached = await local.read(year, month);
    if (cached != null) return cached;
    try {
      final fresh = await remote.fetchMonth(year, month);
      // A failed save must not hide a valid answer.
      try {
        await local.save(fresh);
      } on Object {
        // Ignore: the month is just not cached.
      }
      return fresh;
    } on DioException {
      return null; // offline, 422, 502 or 503
    } on FormatException {
      return null; // invalid response
    }
  }
}

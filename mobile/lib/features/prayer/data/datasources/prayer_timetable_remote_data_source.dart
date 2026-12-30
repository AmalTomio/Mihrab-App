import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../domain/prayer_models.dart';
import '../models/prayer_timetable_parser.dart';

// Why a download failed, in words the UI can explain honestly.
enum TimetableIssue {
  // No official timetable has been published for that year.
  notPublished,
  offline,
  unavailable,
  invalid,
  // The device could not save the download.
  storage,
}

class TimetableFetchException implements Exception {
  const TimetableFetchException(this.issue);

  final TimetableIssue issue;

  @override
  String toString() => 'TimetableFetchException(${issue.name})';
}

final prayerTimetableRemoteDataSourceProvider =
    Provider<PrayerTimetableRemoteDataSource>(
      (ref) => PrayerTimetableRemoteDataSource(ref.watch(dioProvider)),
    );

// Downloads one annual timetable from our backend (never from providers).
class PrayerTimetableRemoteDataSource {
  const PrayerTimetableRemoteDataSource(this._dio);

  final Dio _dio;

  Future<PrayerTimetable> fetchYear(
    TimetableRegion region,
    int year, {
    required DateTime downloadedAt,
    CancelToken? cancelToken,
  }) async {
    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.get<Map<String, dynamic>>(
        'prayer-times/calendar',
        queryParameters: {
          'country_code': region.countryCode,
          'year': year,
          'zone_code': ?region.zoneCode,
        },
        cancelToken: cancelToken,
      );
    } on DioException catch (error) {
      throw TimetableFetchException(_issueFor(error));
    }
    final data = response.data;
    if (data == null) {
      throw const TimetableFetchException(TimetableIssue.invalid);
    }
    try {
      return PrayerTimetableParser.parse(
        Map<String, Object?>.from(data),
        expected: region,
        year: year,
        downloadedAt: downloadedAt,
      );
    } on FormatException {
      throw const TimetableFetchException(TimetableIssue.invalid);
    }
  }

  static TimetableIssue _issueFor(DioException error) {
    final status = error.response?.statusCode;
    if (status == 404) return TimetableIssue.notPublished;
    if (status == 503) return TimetableIssue.unavailable;
    if (status != null) return TimetableIssue.invalid;
    return switch (error.type) {
      DioExceptionType.cancel => TimetableIssue.unavailable,
      _ => TimetableIssue.offline,
    };
  }
}

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../domain/hijri_calendar.dart';

final hijriCalendarRemoteDataSourceProvider =
    Provider<HijriCalendarRemoteDataSource>(
      (ref) => HijriCalendarRemoteDataSource(ref.watch(dioProvider)),
    );

// Downloads one month of calculated Hijri dates from our backend.
class HijriCalendarRemoteDataSource {
  const HijriCalendarRemoteDataSource(this._dio);

  final Dio _dio;

  // Throws DioException on network/HTTP errors and FormatException when the
  // answer is not exactly what we expect.
  Future<HijriCalendarMonth> fetchMonth(int year, int month) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'hijri/calendar',
      queryParameters: {'year': year, 'month': month},
    );
    final data = response.data;
    if (data == null) throw const FormatException('Empty response');
    return HijriCalendarMonth.parse(
      Map<String, Object?>.from(data),
      year: year,
      month: month,
    );
  }
}

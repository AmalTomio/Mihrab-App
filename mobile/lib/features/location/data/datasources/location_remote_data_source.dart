import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../models/device_location.dart';
import '../models/prayer_location.dart';

final locationRemoteDataSourceProvider = Provider<LocationRemoteDataSource>(
  (ref) => LocationRemoteDataSource(ref.watch(dioProvider)),
);

class LocationRemoteDataSource {
  const LocationRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<PrayerLocation>> malaysiaZones({CancelToken? cancelToken}) async {
    final response = await _dio.get<Map<String, Object?>>(
      'prayer-zones',
      queryParameters: {'country_code': 'MY'},
      cancelToken: cancelToken,
    );
    final data = response.data;
    final zones = data?['zones'];
    if (data == null ||
        data['country_code'] != 'MY' ||
        data['coverage'] != 'available' ||
        zones is! List ||
        zones.isEmpty ||
        data['total'] != zones.length) {
      throw const FormatException('Invalid Malaysian prayer zone catalogue');
    }
    final seen = <String>{};
    final parsed = <PrayerLocation>[];
    for (final item in zones) {
      if (item is! Map<String, Object?> ||
          item['country_code'] != 'MY' ||
          item['area_description'] == null) {
        throw const FormatException('Invalid Malaysian prayer zone');
      }
      final zone = PrayerLocation.fromJson({
        ...item,
        'provider': data['provider'],
      });
      if (!seen.add(zone.zoneCode!)) {
        throw const FormatException('Duplicate Malaysian prayer zone');
      }
      parsed.add(zone);
    }
    return List.unmodifiable(parsed);
  }

  /// Null means the provider could not confidently identify one zone.
  Future<PrayerLocation?> resolveMalaysia(
    DeviceLocation location, {
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.post<Map<String, Object?>>(
      'locations/resolve',
      data: {
        'country_code': 'MY',
        'latitude': location.latitude,
        'longitude': location.longitude,
        'accuracy_meters': location.accuracyMeters,
        'is_precise': location.isPrecise,
        if (location.region != null) 'region': location.region,
      },
      cancelToken: cancelToken,
    );
    final data = response.data;
    if (data == null || data['country_code'] != 'MY') {
      throw const FormatException('Invalid location response');
    }
    return switch (data['status']) {
      'unresolved' when data['zone_code'] == null => null,
      'resolved' => PrayerLocation.fromJson({
        ...data,
        'area_description': data['district'],
      }),
      _ => throw const FormatException('Invalid location response status'),
    };
  }
}

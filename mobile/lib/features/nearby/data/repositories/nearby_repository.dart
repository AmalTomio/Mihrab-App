import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../models/nearby_models.dart';

// Reasons a search can fail, already translated for the UI.
enum NearbyFailure { offline, unavailable, invalidResponse, invalidRequest }

class NearbyException implements Exception {
  const NearbyException(this.failure);

  final NearbyFailure failure;
}

final nearbyRepositoryProvider = Provider<NearbyRepository>(
  (ref) => NearbyRepository(ref.watch(dioProvider)),
);

// Longer than the backend's own 40 second overall timeout.
const nearbyReceiveTimeout = Duration(seconds: 45);

// Talks to POST /mosques/nearby and validates the answer.
// Coordinates are only sent in the request body and are never logged.
class NearbyRepository {
  const NearbyRepository(this._dio);

  final Dio _dio;

  Future<NearbyResult> search({
    required double latitude,
    required double longitude,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post<Object?>(
        'mosques/nearby',
        data: {'latitude': latitude, 'longitude': longitude},
        cancelToken: cancelToken,
        // The backend may wait up to 40 s for Overpass, so wait longer than
        // the shared default; otherwise a slow reply looks like "offline".
        options: Options(receiveTimeout: nearbyReceiveTimeout),
      );
      return parse(response.data);
    } on DioException catch (error) {
      throw NearbyException(_map(error));
    }
  }

  // Turn a Dio error into one of our simple failures.
  static NearbyFailure _map(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NearbyFailure.offline;
      case DioExceptionType.badResponse:
        return switch (error.response?.statusCode) {
          422 => NearbyFailure.invalidRequest,
          503 => NearbyFailure.unavailable,
          _ => NearbyFailure.invalidResponse,
        };
      default:
        return NearbyFailure.invalidResponse;
    }
  }

  // Validate the JSON by hand. Any surprise becomes invalidResponse.
  static NearbyResult parse(Object? json) {
    try {
      final data = json as Map<String, Object?>;
      final attribution = data['attribution'] as Map<String, Object?>;
      final routing = data['routing'] as Map<String, Object?>?;
      final places = <NearbyPlace>[];
      for (final item in data['places'] as List<Object?>) {
        places.add(_place(item as Map<String, Object?>));
      }
      return NearbyResult(
        places: List.unmodifiable(places),
        radiusUsedMeters: (data['radius_used_m'] as num).toInt(),
        truncated: data['truncated'] == true,
        attributionText: attribution['text'] as String,
        attributionUrl: attribution['url'] as String,
        routingAvailable: routing?['status'] == 'available',
      );
    } on TypeError {
      throw const NearbyException(NearbyFailure.invalidResponse);
    } on FormatException {
      throw const NearbyException(NearbyFailure.invalidResponse);
    }
  }

  static NearbyPlace _place(Map<String, Object?> json) {
    final latitude = (json['latitude'] as num).toDouble();
    final longitude = (json['longitude'] as num).toDouble();
    final distance = (json['distance_m'] as num).toDouble();
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180 ||
        !distance.isFinite ||
        distance < 0) {
      throw const FormatException('Invalid place');
    }
    return NearbyPlace(
      osmType: json['osm_type'] as String,
      osmId: (json['osm_id'] as num).toInt(),
      latitude: latitude,
      longitude: longitude,
      distanceMeters: distance,
      name: _clean(json['name']),
      address: _address(json['address']),
    );
  }

  // Blank text counts as missing.
  static String? _clean(Object? value) {
    final text = value is String ? value.trim() : '';
    return text.isEmpty ? null : text;
  }

  static String? _address(Object? value) {
    if (value is! Map<String, Object?>) return null;
    final street = [
      _clean(value['house_number']),
      _clean(value['street']),
    ].whereType<String>().join(' ');
    final city = [
      _clean(value['postcode']),
      _clean(value['city']),
    ].whereType<String>().join(' ');
    final line = [street, city].where((p) => p.isNotEmpty).join(', ');
    return line.isEmpty ? null : line;
  }
}

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../datasources/location_remote_data_source.dart';
import '../models/device_location.dart';
import '../models/prayer_location.dart';
import '../services/device_location_service.dart';

final locationPreferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

final deviceLocationServiceProvider = Provider<DeviceLocationService>(
  (ref) => DeviceLocationService(IosLocationPlatform()),
);

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => LocationRepository(
    ref.watch(locationRemoteDataSourceProvider),
    ref.watch(deviceLocationServiceProvider),
    ref.watch(locationPreferencesProvider),
  ),
);

typedef SavedPrayerLocation = ({PrayerLocation selection, bool isManual});

final malaysiaZonesProvider = FutureProvider.autoDispose<List<PrayerLocation>>((
  ref,
) {
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return ref.watch(locationRepositoryProvider).malaysiaZones(cancel);
}, retry: (count, error) => null);

class LocationRepository {
  const LocationRepository(this._remote, this._device, this._preferences);

  static const storageKey = 'prayer_location_v1';

  final LocationRemoteDataSource _remote;
  final DeviceLocationService _device;
  final SharedPreferencesAsync _preferences;

  Future<DeviceLocation> detectDevice({required bool requestPermission}) =>
      _device.detectLocation(requestPermission: requestPermission);

  Future<List<PrayerLocation>> malaysiaZones(CancelToken cancel) =>
      _remote.malaysiaZones(cancelToken: cancel);

  Future<PrayerLocation?> resolve(DeviceLocation location, CancelToken cancel) {
    if (!location.isPrecise ||
        location.accuracyMeters > 500 ||
        location.isGeocodingAmbiguous) {
      return Future.value();
    }
    // Singapore has a national timetable. A precise geocoded country is enough.
    if (location.isSingapore) return Future.value(PrayerLocation.singapore);
    if (!location.isMalaysia) return Future.value();
    return _remote.resolveMalaysia(location, cancelToken: cancel);
  }

  Future<SavedPrayerLocation?> readSelection() async {
    final raw = await _preferences.getString(storageKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      // New data stores 'mode'. Older data only has the 'manual' flag:
      // manual: true becomes manual mode, manual: false becomes automatic.
      final mode = decoded['mode'];
      final legacy = decoded['manual'];
      final bool isManual;
      if (mode is String && LocationMode.values.any((m) => m.name == mode)) {
        isManual = mode == LocationMode.manual.name;
      } else if (legacy is bool) {
        isManual = legacy;
      } else {
        return null;
      }
      return (selection: PrayerLocation.fromJson(decoded), isManual: isManual);
    } on FormatException {
      return null;
    }
  }

  Future<void> saveSelection(
    PrayerLocation? selection, {
    required bool manual,
  }) {
    if (selection == null) return _preferences.remove(storageKey);
    return _preferences.setString(
      storageKey,
      jsonEncode({
        ...selection.toJson(),
        'mode': (manual ? LocationMode.manual : LocationMode.automatic).name,
        // Kept so an older app version can still read the saved choice.
        'manual': manual,
      }),
    );
  }
}

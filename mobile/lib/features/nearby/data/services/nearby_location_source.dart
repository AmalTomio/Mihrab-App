import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../location/data/services/device_location_service.dart';

// One foreground reading of the device position for a Nearby search.
typedef NearbyFix = ({double latitude, double longitude, bool isPrecise});

final nearbyLocationSourceProvider = Provider<NearbyLocationSource>(
  (ref) => NearbyLocationSource(IosLocationPlatform()),
);

// Reads the device location once. It does not reverse-geocode (so it works
// offline until the search itself) and never tracks in the background.
class NearbyLocationSource {
  const NearbyLocationSource(this._platform);

  final LocationPlatform _platform;

  // Throws DeviceLocationException, or TimeoutException when no fix arrives.
  Future<NearbyFix> current({bool requestPermission = false}) async {
    if (!await _platform.isLocationEnabled()) {
      throw const DeviceLocationException(LocationFailure.servicesDisabled);
    }
    var permission = await _platform.checkPermission();
    if (permission == LocationPermission.denied && requestPermission) {
      permission = await _platform.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const DeviceLocationException(
        LocationFailure.permissionDeniedForever,
      );
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const DeviceLocationException(LocationFailure.permissionDenied);
    }
    final fix = await _platform.getPosition();
    if (!fix.latitude.isFinite ||
        !fix.longitude.isFinite ||
        fix.latitude.abs() > 90 ||
        fix.longitude.abs() > 180) {
      throw const DeviceLocationException(LocationFailure.invalidPosition);
    }
    return (
      latitude: fix.latitude,
      longitude: fix.longitude,
      isPrecise: fix.isPrecise,
    );
  }
}

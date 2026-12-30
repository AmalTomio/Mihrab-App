import 'package:geolocator/geolocator.dart';

import '../../location/data/services/device_location_service.dart';

// A device position for Qibla. No country or timetable is involved, so Qibla
// works anywhere in the world.
typedef QiblaFix = ({
  double latitude,
  double longitude,
  double accuracyMeters,
  bool isPrecise,
});

// Gets coordinates from the foreground location platform. Throws
// DeviceLocationException with the same failure reasons as prayer location.
class QiblaLocationSource {
  QiblaLocationSource(this._platform);

  final LocationPlatform _platform;

  // Only asks for permission when [requestPermission] is true (a user tap).
  Future<QiblaFix> locate({bool requestPermission = false}) async {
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
    if (!fix.latitude.isFinite || !fix.longitude.isFinite) {
      throw const DeviceLocationException(LocationFailure.invalidPosition);
    }
    return fix;
  }
}

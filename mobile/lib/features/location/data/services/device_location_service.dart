import 'dart:async';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../models/device_location.dart';

// Describe a small group of values returned by the GPS sensor.
typedef LocationFix = ({
  double latitude,
  double longitude,
  double accuracyMeters,
  bool isPrecise,
});

// Describe the different reasons location detection can fail.
enum LocationFailure {
  servicesDisabled,
  permissionDenied,
  permissionDeniedForever,
  invalidPosition,
  countryUnavailable,
}

// Give our application a clear explanation of a location problem.
class DeviceLocationException implements Exception {
  const DeviceLocationException(this.failure);

  final LocationFailure failure;
}

// This interface describes the location tools our service needs.
// Tests can provide pretend tools instead of using real GPS.
abstract interface class LocationPlatform {
  Future<bool> isLocationEnabled();

  Future<LocationPermission> checkPermission();

  Future<LocationPermission> requestPermission();

  Future<LocationFix> getPosition();

  Future<List<Placemark>> reverseGeocode(double latitude, double longitude);
}

// This class communicates with the actual iOS location services.
class IosLocationPlatform implements LocationPlatform {
  IosLocationPlatform() : _geocoding = Geocoding();

  // Create one tool for translating coordinates into place names.
  final Geocoding _geocoding;

  // Check whether the device's location services are switched on.
  @override
  Future<bool> isLocationEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  // Check whether the app already has location permission.
  @override
  Future<LocationPermission> checkPermission() {
    return Geolocator.checkPermission();
  }

  // Ask the user for permission through the native iOS dialog.
  @override
  Future<LocationPermission> requestPermission() {
    return Geolocator.requestPermission();
  }

  // Ask the device for its current geographical position.
  @override
  Future<LocationFix> getPosition() async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    // Check whether the device is allowed to give precise coordinates.
    final accuracyStatus = await Geolocator.getLocationAccuracy();

    return (
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracy,
      isPrecise: accuracyStatus == LocationAccuracyStatus.precise,
    );
  }

  // Translate coordinates into a country, state and locality.
  @override
  Future<List<Placemark>> reverseGeocode(double latitude, double longitude) {
    return _geocoding
        .placemarkFromCoordinates(latitude, longitude)
        .timeout(const Duration(seconds: 10));
  }
}

// This service organizes the steps needed to detect a location.
class DeviceLocationService {
  DeviceLocationService(this._platform);

  final LocationPlatform _platform;

  // Detect the user's current location.
  //
  // Only ask for permission when explicitly allowed by our UI.
  // This prevents repeated permission requests on every app launch.
  Future<DeviceLocation> detectLocation({
    bool requestPermission = false,
  }) async {
    // First, make sure the device's location service is enabled.
    final enabled = await _platform.isLocationEnabled();

    if (!enabled) {
      throw const DeviceLocationException(LocationFailure.servicesDisabled);
    }

    // Find out whether the user has already granted permission.
    var permission = await _platform.checkPermission();

    // Ask for permission only when the user chooses to do so.
    if (permission == LocationPermission.denied && requestPermission) {
      permission = await _platform.requestPermission();
    }

    // The user must visit iOS Settings to change this permission.
    if (permission == LocationPermission.deniedForever) {
      throw const DeviceLocationException(
        LocationFailure.permissionDeniedForever,
      );
    }

    // Only continue when the device has granted location access.
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const DeviceLocationException(LocationFailure.permissionDenied);
    }

    // Retrieve the device's geographical position.
    final fix = await _platform.getPosition();

    // Reject broken or impossible location information.
    if (!fix.latitude.isFinite ||
        !fix.longitude.isFinite ||
        fix.latitude < -90 ||
        fix.latitude > 90 ||
        fix.longitude < -180 ||
        fix.longitude > 180 ||
        !fix.accuracyMeters.isFinite ||
        fix.accuracyMeters < 0) {
      throw const DeviceLocationException(LocationFailure.invalidPosition);
    }

    // Ask the geocoding service where these coordinates belong.
    final placemarks = await _platform.reverseGeocode(
      fix.latitude,
      fix.longitude,
    );

    // Never guess the country when no location was found.
    if (placemarks.isEmpty) {
      throw const DeviceLocationException(LocationFailure.countryUnavailable);
    }

    // The first result is normally the closest matching address.
    final place = placemarks.first;

    // Convert the country code into uppercase letters.
    final countryCode = place.isoCountryCode?.trim().toUpperCase() ?? '';

    // Reject missing or incorrectly shaped country codes.
    if (!RegExp(r'^[A-Z]{2}$').hasMatch(countryCode)) {
      throw const DeviceLocationException(LocationFailure.countryUnavailable);
    }

    // Conflicting Malaysian administrative areas can straddle a prayer zone boundary.
    // Missing area details alone are not evidence of a conflicting location.
    final malaysianAreas = <String>{};
    var isGeocodingAmbiguous = false;
    for (final candidate in placemarks) {
      final code = candidate.isoCountryCode?.trim().toUpperCase() ?? '';
      if (!RegExp(r'^[A-Z]{2}$').hasMatch(code)) continue;
      if (code != countryCode) {
        isGeocodingAmbiguous = true;
        break;
      }
      if (code == 'MY') {
        final area = candidate.administrativeArea
            ?.trim()
            .toLowerCase()
            .replaceAll(RegExp(r'\s+'), ' ');
        if (area != null && area.isNotEmpty) malaysianAreas.add(area);
      }
    }
    isGeocodingAmbiguous = isGeocodingAmbiguous || malaysianAreas.length > 1;

    // Only a real city counts: never subLocality, name or thoroughfare
    // (neighbourhoods such as "Seksyen 13" are not municipalities).
    final state = _normalize(place.administrativeArea);
    String? locality, district;
    for (final candidate in placemarks) {
      if (candidate.isoCountryCode?.trim().toUpperCase() != countryCode) {
        continue;
      }
      final city = candidate.locality?.trim();
      if (locality == null &&
          city != null &&
          city.isNotEmpty &&
          _normalize(city) != state) {
        locality = city;
      }
      final area = candidate.subAdministrativeArea?.trim();
      if (district == null &&
          area != null &&
          area.isNotEmpty &&
          _normalize(area) != state) {
        district = area;
      }
    }

    // Combine GPS measurements and readable place information.
    return DeviceLocation(
      latitude: fix.latitude,
      longitude: fix.longitude,
      accuracyMeters: fix.accuracyMeters,
      isPrecise: fix.isPrecise,
      countryCode: countryCode,
      countryName: place.country,
      region: place.administrativeArea,
      locality: locality,
      district: district,
      isGeocodingAmbiguous: isGeocodingAmbiguous,
    );
  }

  // "Selangor Darul Ehsan" and "selangor" compare equal.
  static String _normalize(String? name) => (name ?? '')
      .toLowerCase()
      .replaceAll(RegExp(r"\bdarul\s+[\w'’]+"), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

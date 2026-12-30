import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/navigation_urls.dart';

final mapLauncherProvider = Provider<MapLauncher>((ref) => MapLauncher());

// Thin wrapper over url_launcher so tests can replace it.
class MapLauncher {
  Future<bool> canOpen(Uri uri) => canLaunchUrl(uri);

  // Apple Maps is always offered; Google Maps and Waze only when installed.
  Future<List<NavigationTarget>> targetsFor(
    double latitude,
    double longitude, {
    String? name,
  }) async {
    final google = googleMapsUri(latitude, longitude);
    final waze = wazeUri(latitude, longitude);
    return [
      NavigationTarget(
        'Apple Maps',
        appleMapsUri(latitude, longitude, name: name),
      ),
      if (await canOpen(google)) NavigationTarget('Google Maps', google),
      if (await canOpen(waze)) NavigationTarget('Waze', waze),
    ];
  }

  Future<bool> open(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);
}

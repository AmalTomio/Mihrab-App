import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/core/l10n/language_view_model.dart';
import 'package:mihrab/core/network/dio_provider.dart';
import 'package:mihrab/features/location/data/services/device_location_service.dart';
import 'package:mihrab/features/nearby/data/repositories/nearby_repository.dart';
import 'package:mihrab/features/nearby/data/services/map_launcher.dart';
import 'package:mihrab/features/nearby/data/services/nearby_location_source.dart';
import 'package:mihrab/features/nearby/domain/nearby_formatters.dart';
import 'package:mihrab/features/nearby/domain/navigation_urls.dart';
import 'package:mihrab/features/nearby/presentation/pages/nearby_page.dart';
import 'package:mihrab/features/nearby/presentation/viewmodels/nearby_view_model.dart';

Map<String, Object?> body({
  List<Map<String, Object?>>? places,
  int radius = 3000,
}) => {
  'total': (places ?? [_place()]).length,
  'radius_used_m': radius,
  'truncated': false,
  'provider': 'openstreetmap_overpass',
  'attribution': {
    'text': '© OpenStreetMap contributors',
    'url': 'https://www.openstreetmap.org/copyright',
  },
  'routing': {
    'status': 'unavailable',
    'reason': 'no_routing_provider_selected',
  },
  'places': places ?? [_place()],
};

Map<String, Object?> _place({
  Object? name = 'Masjid Negara',
  Object? address,
}) => {
  'name': name,
  'address':
      address ??
      {
        'house_number': null,
        'street': 'Jalan Perdana',
        'city': 'Kuala Lumpur',
        'postcode': null,
      },
  'osm_type': 'way',
  'osm_id': 42,
  'latitude': 3.142,
  'longitude': 101.69,
  'distance_m': 1234.0,
  'distance_kind': 'straight_line',
};

// Fake HTTP layer: returns a fixed status and JSON, or throws.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter({this.status = 200, this.json, this.error});
  final int status;
  final Object? json;
  final DioException? error;

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? s,
    Future<void>? c,
  ) async {
    if (error != null) throw error!.copyWith(requestOptions: o);
    return ResponseBody.fromString(
      jsonEncode(json),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

NearbyRepository repo(FakeAdapter a) => NearbyRepository(
  Dio(BaseOptions(baseUrl: 'http://x/'))..httpClientAdapter = a,
);

class _Source implements NearbyLocationSource {
  _Source({this.error});
  final Object? error;
  @override
  Future<NearbyFix> current({bool requestPermission = false}) async {
    if (error != null) throw error!;
    return (latitude: 3.1, longitude: 101.6, isPrecise: false);
  }
}

class _Launcher extends MapLauncher {
  _Launcher(this.installed);
  final Set<String> installed;
  final opened = <Uri>[];
  @override
  Future<bool> canOpen(Uri uri) async => installed.contains(uri.scheme);
  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return true;
  }
}

ProviderContainer container(NearbyRepository r, NearbyLocationSource s) =>
    ProviderContainer(
      overrides: [
        nearbyRepositoryProvider.overrideWithValue(r),
        nearbyLocationSourceProvider.overrideWithValue(s),
      ],
    );

void main() {
  group('parsing', () {
    test('parses a full response and joins the address', () async {
      final r = await repo(FakeAdapter(json: body()))
          .search(latitude: 3, longitude: 101);
      expect(r.places.single.name, 'Masjid Negara');
      expect(r.places.single.address, 'Jalan Perdana, Kuala Lumpur');
      expect(r.radiusUsedMeters, 3000);
      expect(r.routingAvailable, isFalse);
      expect(r.attributionText, contains('OpenStreetMap'));
    });

    test('null name and empty address stay null', () {
      final r = NearbyRepository.parse(
        body(
          places: [
            _place(
              name: null,
              address: {
                'house_number': null,
                'street': ' ',
                'city': null,
                'postcode': null,
              },
            ),
          ],
        ),
      );
      expect(r.places.single.name, isNull);
      expect(r.places.single.address, isNull);
    });

    test('malformed payloads become invalidResponse', () {
      for (final bad in [
        null,
        'x',
        <String, Object?>{},
        body(places: [_place()..['latitude'] = 'a']),
        body(places: [_place()..['latitude'] = 99.0]),
      ]) {
        expect(
          () => NearbyRepository.parse(bad),
          throwsA(
            isA<NearbyException>().having(
              (e) => e.failure,
              'failure',
              NearbyFailure.invalidResponse,
            ),
          ),
        );
      }
    });
  });

  group('error mapping', () {
    Future<NearbyFailure> failure(FakeAdapter a) async {
      try {
        await repo(a).search(latitude: 3, longitude: 101);
      } on NearbyException catch (e) {
        return e.failure;
      }
      fail('no exception');
    }

    test('waits 45 s for the backend and maps a late 503', () async {
      final a = FakeAdapter(status: 503, json: {});
      final dio = Dio(BaseOptions(baseUrl: 'http://x/'))..httpClientAdapter = a;
      Duration? seen;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            seen = o.receiveTimeout;
            h.next(o);
          },
        ),
      );
      await expectLater(
        NearbyRepository(dio).search(latitude: 3.1, longitude: 101.6),
        throwsA(
          isA<NearbyException>().having(
            (e) => e.failure,
            'failure',
            NearbyFailure.unavailable,
          ),
        ),
      );
      expect(seen, const Duration(seconds: 45));
    });

    test('maps statuses and network errors', () async {
      expect(
        await failure(FakeAdapter(status: 503, json: {})),
        NearbyFailure.unavailable,
      );
      expect(
        await failure(FakeAdapter(status: 502, json: {})),
        NearbyFailure.invalidResponse,
      );
      expect(
        await failure(FakeAdapter(status: 422, json: {})),
        NearbyFailure.invalidRequest,
      );
      expect(
        await failure(
          FakeAdapter(
            error: DioException(
              requestOptions: RequestOptions(),
              type: DioExceptionType.connectionError,
            ),
          ),
        ),
        NearbyFailure.offline,
      );
    });
  });

  group('view model', () {
    test('success then empty', () async {
      final c = container(repo(FakeAdapter(json: body())), _Source());
      addTearDown(c.dispose);
      await c.read(nearbyViewModelProvider.notifier).search();
      final s = c.read(nearbyViewModelProvider);
      expect(s.phase, NearbyPhase.results);
      expect(s.isPrecise, isFalse);

      final e = container(
        repo(FakeAdapter(json: body(places: [], radius: 25000))),
        _Source(),
      );
      addTearDown(e.dispose);
      await e.read(nearbyViewModelProvider.notifier).search();
      expect(e.read(nearbyViewModelProvider).phase, NearbyPhase.empty);
    });

    test('location and network problems', () async {
      Future<NearbyProblem?> run(
        NearbyLocationSource s, [
        FakeAdapter? a,
      ]) async {
        final c = container(repo(a ?? FakeAdapter(json: body())), s);
        addTearDown(c.dispose);
        await c.read(nearbyViewModelProvider.notifier).search();
        return c.read(nearbyViewModelProvider).problem;
      }

      expect(
        await run(
          _Source(
            error: const DeviceLocationException(
              LocationFailure.permissionDenied,
            ),
          ),
        ),
        NearbyProblem.permissionDenied,
      );
      expect(
        await run(
          _Source(
            error: const DeviceLocationException(
              LocationFailure.servicesDisabled,
            ),
          ),
        ),
        NearbyProblem.servicesDisabled,
      );
      expect(
        await run(_Source(error: TimeoutException('t'))),
        NearbyProblem.locationTimeout,
      );
      expect(
        await run(_Source(), FakeAdapter(status: 503, json: {})),
        NearbyProblem.unavailable,
      );
    });

    test('keeps the last result after a failed retry', () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://x/'))
        ..httpClientAdapter = FakeAdapter(json: body());
      final c = ProviderContainer(
        overrides: [
          nearbyRepositoryProvider.overrideWithValue(NearbyRepository(dio)),
          nearbyLocationSourceProvider.overrideWithValue(_Source()),
        ],
      );
      addTearDown(c.dispose);
      await c.read(nearbyViewModelProvider.notifier).search();
      dio.httpClientAdapter = FakeAdapter(status: 503, json: {});
      await c.read(nearbyViewModelProvider.notifier).search();
      final s = c.read(nearbyViewModelProvider);
      expect(s.phase, NearbyPhase.problem);
      expect(s.result, isNotNull);
    });
  });

  group('navigation urls', () {
    test('Apple Maps encodes the name and uses place coordinates', () {
      expect(
        appleMapsUri(3.142, 101.6918, name: 'Masjid & Surau #1').toString(),
        'https://maps.apple.com/?daddr=3.142000,101.691800&q=Masjid%20%26%20Surau%20%231',
      );
      expect(
        appleMapsUri(3.142, 101.6918).toString(),
        'https://maps.apple.com/?daddr=3.142000,101.691800',
      );
    });
    test('Google and Waze', () {
      expect(
        googleMapsUri(3.142, 101.6918).toString(),
        'comgooglemaps://?daddr=3.142000,101.691800',
      );
      expect(
        wazeUri(3.142, 101.6918).toString(),
        'waze://?ll=3.142000,101.691800&navigate=yes',
      );
    });
    test(
      'launcher offers Apple always and others only when installed',
      () async {
        final none = await _Launcher({}).targetsFor(3, 101);
        expect(none.map((t) => t.label), ['Apple Maps']);
        final all = await _Launcher({'comgooglemaps', 'waze'})
            .targetsFor(3, 101);
        expect(all.map((t) => t.label), ['Apple Maps', 'Google Maps', 'Waze']);
      },
    );
  });

  test('formatters', () {
    expect(formatDistance(349.6), '350 m');
    expect(formatDistance(1234), '1.2 km');
    expect(formatRadius(3000), '3 km');
  });

  group('page', () {
    Future<void> pump(
      WidgetTester t,
      NearbyRepository r,
      NearbyLocationSource s,
    ) async {
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            nearbyRepositoryProvider.overrideWithValue(r),
            nearbyLocationSourceProvider.overrideWithValue(s),
            dioProvider.overrideWithValue(Dio()),
          ],
          child: const CupertinoApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CupertinoPageScaffold(child: NearbyPage()),
          ),
        ),
      );
    }

    testWidgets('disclosure, then list with attribution', (t) async {
      await pump(
        t,
        repo(FakeAdapter(json: body(places: [_place(), _place(name: null)]))),
        _Source(),
      );
      expect(find.textContaining('OpenStreetMap Overpass'), findsOneWidget);
      await t.tap(find.text('Search nearby'));
      await t.pumpAndSettle();
      expect(find.text('Masjid Negara'), findsOneWidget);
      expect(find.text('Unnamed mosque/surau'), findsOneWidget);
      expect(find.text('1.2 km straight-line'), findsNWidgets(2));
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
      expect(find.textContaining('Routing unavailable'), findsOneWidget);
      expect(find.text('Directions'), findsNWidgets(2));
    });

    testWidgets('empty state', (t) async {
      await pump(
        t,
        repo(FakeAdapter(json: body(places: [], radius: 25000))),
        _Source(),
      );
      await t.tap(find.text('Search nearby'));
      await t.pumpAndSettle();
      expect(find.text('No mosques or surau found'), findsOneWidget);
      expect(find.textContaining('25 km'), findsOneWidget);
    });

    testWidgets('503 error shows retry', (t) async {
      await pump(t, repo(FakeAdapter(status: 503, json: {})), _Source());
      await t.tap(find.text('Search nearby'));
      await t.pumpAndSettle();
      expect(find.text('Search temporarily unavailable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });
}

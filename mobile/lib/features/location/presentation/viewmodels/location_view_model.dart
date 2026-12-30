import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/clock.dart';
import '../../data/models/device_location.dart';
import '../../data/models/prayer_location.dart';
import '../../data/repositories/location_repository.dart';
import '../../data/services/device_location_service.dart';

enum PrayerLocationIssue {
  permissionDenied,
  permissionRestricted,
  servicesDisabled,
  positionUnavailable,
  ambiguous,
  unsupported,
  offline,
  providerUnavailable,
  providerInvalid,
  storage,
}

class PrayerLocationState {
  const PrayerLocationState({
    this.selection,
    this.device,
    this.isManual = false,
    this.isLastConfirmed = false,
    this.isLocating = false,
    this.isSaving = false,
    this.issue,
  });

  final PrayerLocation? selection;
  final DeviceLocation? device;
  final bool isManual;
  final bool isLastConfirmed;
  final bool isLocating;
  final bool isSaving;
  final PrayerLocationIssue? issue;

  LocationMode get mode =>
      isManual ? LocationMode.manual : LocationMode.automatic;
}

// Automatic refreshes on open/resume are skipped inside this window.
const locationRefreshThrottle = Duration(minutes: 15);

final locationViewModelProvider =
    AsyncNotifierProvider<LocationViewModel, PrayerLocationState>(
      LocationViewModel.new,
      retry: (count, error) => null,
    );

class LocationViewModel extends AsyncNotifier<PrayerLocationState> {
  CancelToken? _locationRequest;
  // When the last automatic fix succeeded. Memory only, so a fresh launch
  // always refreshes once.
  DateTime? _lastFixAt;
  // A manual choice can arrive while an automatic location is being saved.
  Future<void> _lastWrite = Future<void>.value();

  @override
  Future<PrayerLocationState> build() async {
    final repository = ref.watch(locationRepositoryProvider);
    ref.onDispose(() => _locationRequest?.cancel());
    try {
      final saved = await repository.readSelection();
      return PrayerLocationState(
        selection: saved?.selection,
        isManual: saved?.isManual ?? false,
        isLastConfirmed: saved != null && !saved.isManual,
      );
    } on Exception {
      return const PrayerLocationState(issue: PrayerLocationIssue.storage);
    }
  }

  // Refreshes the automatic location (foreground only). Open/resume callers
  // use the defaults: throttled, and never showing the permission dialog.
  // A user tap passes [force] and [requestPermission]. Manual mode is never
  // touched; use [useAutomatic] to leave it.
  Future<void> refresh({
    bool requestPermission = false,
    bool force = false,
  }) async {
    await future;
    if (!ref.mounted) return;
    final previous = state.requireValue;
    if (previous.isSaving || previous.isLocating || previous.isManual) return;
    final lastFix = _lastFixAt;
    if (!force &&
        lastFix != null &&
        ref.read(clockProvider)().difference(lastFix) <
            locationRefreshThrottle) {
      return;
    }

    final repository = ref.read(locationRepositoryProvider);
    final request = _locationRequest = CancelToken();
    state = AsyncData(
      PrayerLocationState(
        selection: previous.selection,
        device: previous.device,
        isLastConfirmed: previous.selection != null,
        isLocating: true,
      ),
    );
    DeviceLocation? device;
    try {
      device = await repository.detectDevice(
        requestPermission: requestPermission,
      );
      if (!_isCurrent(request)) return;
      if (device.isGeocodingAmbiguous) {
        _keepLastKnown(previous, device, PrayerLocationIssue.ambiguous);
        return;
      }
      if (!device.isSupported) {
        await _rejectUnsupported(request, repository, previous, device);
        return;
      }
      final resolved = await repository.resolve(device, request);
      if (!_isCurrent(request)) return;
      if (resolved == null) {
        _keepLastKnown(previous, device, PrayerLocationIssue.ambiguous);
        return;
      }
      // Remember the coarse city name for display (Malaysia only).
      final selected = resolved.countryCode == 'MY'
          ? resolved.withLocality(device.locality, district: device.district)
          : resolved;
      final saved = await _save(repository, selected, manual: false);
      if (!_isCurrent(request)) return;
      _lastFixAt = ref.read(clockProvider)();
      state = AsyncData(
        PrayerLocationState(
          selection: selected,
          device: device,
          issue: saved ? null : PrayerLocationIssue.storage,
        ),
      );
    } on Exception catch (error) {
      if (!_isCurrent(request)) return;
      final issue = switch (error) {
        DeviceLocationException() => switch (error.failure) {
          LocationFailure.servicesDisabled =>
            PrayerLocationIssue.servicesDisabled,
          LocationFailure.permissionDenied =>
            PrayerLocationIssue.permissionDenied,
          LocationFailure.permissionDeniedForever =>
            PrayerLocationIssue.permissionRestricted,
          _ => PrayerLocationIssue.positionUnavailable,
        },
        TimeoutException() => PrayerLocationIssue.positionUnavailable,
        DioException() => _networkIssue(error),
        FormatException() => PrayerLocationIssue.providerInvalid,
        PlatformException() ||
        MissingPluginException() => PrayerLocationIssue.positionUnavailable,
        _ => PrayerLocationIssue.positionUnavailable,
      };
      _keepLastKnown(previous, device, issue);
    } finally {
      if (identical(_locationRequest, request)) _locationRequest = null;
    }
  }

  Future<bool> selectManually(PrayerLocation selected) async {
    await future;
    if (!ref.mounted) return false;
    final previous = state.requireValue;
    if (previous.isSaving) return false;
    _locationRequest?.cancel();
    final repository = ref.read(locationRepositoryProvider);
    state = AsyncData(
      PrayerLocationState(
        selection: previous.selection,
        device: previous.device,
        isManual: previous.isManual,
        isLastConfirmed: previous.isLastConfirmed,
        isSaving: true,
      ),
    );
    final saved = await _save(repository, selected, manual: true);
    if (!ref.mounted) return false;
    state = AsyncData(
      PrayerLocationState(
        selection: saved ? selected : previous.selection,
        device: previous.device,
        isManual: saved || previous.isManual,
        isLastConfirmed: !saved && previous.isLastConfirmed,
        issue: saved ? null : PrayerLocationIssue.storage,
      ),
    );
    return saved;
  }

  // Leaves manual mode and refreshes from the device (user action, so it may
  // show the permission dialog). The manual pick stays visible as "last known"
  // until a fix replaces it.
  Future<void> useAutomatic() async {
    await future;
    if (!ref.mounted) return;
    final previous = state.requireValue;
    if (previous.isSaving) return;
    final selection = previous.selection;
    if (previous.isManual && selection != null) {
      final saved = await _save(
        ref.read(locationRepositoryProvider),
        selection,
        manual: false,
      );
      if (!ref.mounted) return;
      if (!saved) {
        state = AsyncData(
          PrayerLocationState(
            selection: selection,
            device: previous.device,
            isManual: true,
            issue: PrayerLocationIssue.storage,
          ),
        );
        return;
      }
    }
    state = AsyncData(
      PrayerLocationState(
        selection: selection,
        device: previous.device,
        isLastConfirmed: selection != null,
      ),
    );
    await refresh(requestPermission: true, force: true);
  }

  bool _isCurrent(CancelToken request) =>
      ref.mounted &&
      identical(request, _locationRequest) &&
      !request.isCancelled;

  // Failure while automatic: never invent a zone. Keep the last automatic
  // selection, labelled "last known", or none so the UI asks for a manual pick.
  void _keepLastKnown(
    PrayerLocationState previous,
    DeviceLocation? device,
    PrayerLocationIssue issue,
  ) {
    state = AsyncData(
      PrayerLocationState(
        selection: previous.selection,
        device: device,
        isLastConfirmed: previous.selection != null,
        issue: issue,
      ),
    );
  }

  // A precise fix in an unsupported country: the old zone is wrong, and there
  // is no Malaysian fallback, so clear it and show the unavailable state.
  Future<void> _rejectUnsupported(
    CancelToken request,
    LocationRepository repository,
    PrayerLocationState previous,
    DeviceLocation device,
  ) async {
    if (previous.selection != null) {
      await _save(repository, null, manual: false);
    }
    if (!_isCurrent(request)) return;
    _lastFixAt = ref.read(clockProvider)();
    state = AsyncData(
      PrayerLocationState(
        device: device,
        issue: PrayerLocationIssue.unsupported,
      ),
    );
  }

  Future<bool> _save(
    LocationRepository repository,
    PrayerLocation? selection, {
    required bool manual,
  }) async {
    final write = _lastWrite.then(
      (_) => repository.saveSelection(selection, manual: manual),
    );
    _lastWrite = write.then<void>((_) {}, onError: (Object _) {});
    try {
      await write;
      return true;
    } on Exception {
      return false;
    }
  }

  static PrayerLocationIssue _networkIssue(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => PrayerLocationIssue.offline,
      _ when error.response?.statusCode == 503 =>
        PrayerLocationIssue.providerUnavailable,
      _ => PrayerLocationIssue.providerInvalid,
    };
  }
}

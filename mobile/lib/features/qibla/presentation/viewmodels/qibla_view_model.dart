import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../location/data/services/device_location_service.dart';
import '../../../location/presentation/viewmodels/location_view_model.dart';
import '../../../settings/presentation/viewmodels/haptics_view_model.dart';
import '../../data/heading_source.dart';
import '../../data/qibla_location_source.dart';
import '../../domain/qibla_math.dart';

final qiblaLocationSourceProvider = Provider<QiblaLocationSource>(
  (ref) => QiblaLocationSource(IosLocationPlatform()),
);

// Debug builds only: `--dart-define=QIBLA_DEBUG_HEADING=292` pins the heading
// (whole degrees from true north) so the aligned ring can be shown on a simulator.
// --dart-define also applies to release builds; release is safe only because
// the provider below requires `kDebugMode`, so the pinned heading is ignored.
const _debugHeading = int.fromEnvironment(
  'QIBLA_DEBUG_HEADING',
  defaultValue: -1,
);

class _FixedHeadingSource implements HeadingSource {
  @override
  Stream<HeadingSample> watch() => Stream.periodic(
    const Duration(milliseconds: 200),
    (_) => const HeadingSample(
      trueHeading: _debugHeading + 0.0,
      accuracyDegrees: 5,
    ),
  );
}

final headingSourceProvider = Provider<HeadingSource>(
  (ref) => kDebugMode && _debugHeading >= 0
      ? _FixedHeadingSource()
      : EventChannelHeadingSource(),
);

// The alignment buzz. Tests replace this to count calls.
final qiblaHapticProvider = Provider<void Function()>(
  (ref) =>
      () => unawaited(HapticFeedback.mediumImpact().catchError((Object _) {})),
);

enum QiblaLocationStatus {
  locating,
  ready,
  permissionDenied,
  permissionRestricted,
  servicesDisabled,
  unavailable,
}

// [invalid]: sensor present, but iOS gives no true north (or no accuracy) yet.
enum QiblaHeadingStatus {
  starting,
  live,
  unavailable,
  permissionDenied,
  invalid,
}

// What the user should be told. Derived from the state, never recalculated.
enum QiblaGuide {
  aligned,
  turnLeft,
  turnRight,
  calibrate,
  headingUnavailable,
  northUpPreview,
  noDirection,
}

// How trustworthy the live heading is. Thresholds are in degrees of error.
enum HeadingQuality { good, fair, poor }

const goodAccuracyDegrees = 15.0;
const fairAccuracyDegrees = 25.0;

// Newest samples averaged together; trades a little lag for a steady arrow.
const _smoothingWindow = 6;

class QiblaState {
  const QiblaState({
    this.locationStatus = QiblaLocationStatus.locating,
    this.bearing,
    this.isApproximate = false,
    this.headingStatus = QiblaHeadingStatus.starting,
    this.heading,
    this.accuracy,
    this.aligned = false,
  });

  final QiblaLocationStatus locationStatus;

  // Degrees from true north to the Kaaba. Null when unknown or undefined.
  final double? bearing;

  // Approximate location permission (or a very coarse fix): bearing is shown
  // with a warning because it may be off.
  final bool isApproximate;
  final QiblaHeadingStatus headingStatus;

  // Smoothed true heading and its latest accuracy. Null means no reading.
  final double? heading;
  final double? accuracy;
  final bool aligned;

  // The heading only counts as live when a valid reading exists.
  double? get liveHeading =>
      headingStatus == QiblaHeadingStatus.live ? heading : null;

  HeadingQuality? get quality {
    final a = accuracy;
    if (liveHeading == null || a == null) return null;
    if (a <= goodAccuracyDegrees) return HeadingQuality.good;
    return a <= fairAccuracyDegrees ? HeadingQuality.fair : HeadingQuality.poor;
  }

  // Degrees to turn (positive = clockwise) to face Qibla. Null without both.
  double? get turnDegrees {
    final b = bearing, h = liveHeading;
    return b == null || h == null ? null : shortestTurn(h, b);
  }

  // The single status shown by both the mini and the full compass.
  QiblaGuide get guide {
    if (bearing == null) return QiblaGuide.noDirection;
    final turn = turnDegrees;
    if (turn == null) {
      // Still starting is a plain preview; a failed sensor is "unavailable".
      return headingStatus == QiblaHeadingStatus.starting
          ? QiblaGuide.northUpPreview
          : QiblaGuide.headingUnavailable;
    }
    if (quality == HeadingQuality.poor) return QiblaGuide.calibrate;
    if (aligned) return QiblaGuide.aligned;
    return turn > 0 ? QiblaGuide.turnRight : QiblaGuide.turnLeft;
  }

  QiblaState copyWith({
    QiblaLocationStatus? locationStatus,
    double? bearing,
    bool clearBearing = false,
    bool? isApproximate,
    QiblaHeadingStatus? headingStatus,
    double? heading,
    double? accuracy,
    bool clearHeading = false,
    bool? aligned,
  }) {
    return QiblaState(
      locationStatus: locationStatus ?? this.locationStatus,
      bearing: clearBearing ? null : bearing ?? this.bearing,
      isApproximate: isApproximate ?? this.isApproximate,
      headingStatus: headingStatus ?? this.headingStatus,
      heading: clearHeading ? null : heading ?? this.heading,
      accuracy: clearHeading ? null : accuracy ?? this.accuracy,
      aligned: aligned ?? this.aligned,
    );
  }
}

final qiblaViewModelProvider =
    NotifierProvider.autoDispose<QiblaViewModel, QiblaState>(
      QiblaViewModel.new,
    );

// One source of truth for the mini compass and the full-screen compass.
class QiblaViewModel extends Notifier<QiblaState> {
  StreamSubscription<HeadingSample>? _headingSub;
  final List<double> _window = [];
  int _locationRun = 0;

  @override
  QiblaState build() {
    final lifecycle = AppLifecycleListener(
      // Stop the sensor in the background; restart and re-locate on resume.
      onHide: _stopHeading,
      onShow: _startHeading,
      // Coming back from Settings (e.g. permission re-granted) re-reads too.
      onResume: () => unawaited(refreshLocation()),
    );
    // A finished location refresh or a new selection moves the device, so the
    // bearing must follow. Never prompts: refreshLocation defaults to no ask.
    ref.listen(locationViewModelProvider, (previous, next) {
      final before = previous?.value;
      final after = next.value;
      if (after == null || after.isLocating) return;
      if (before == null ||
          before.isLocating ||
          before.selection != after.selection ||
          before.device != after.device) {
        unawaited(refreshLocation());
      }
    });
    ref.onDispose(() {
      lifecycle.dispose();
      _locationRun++;
      unawaited(_headingSub?.cancel());
    });
    // Start after build so state can be written.
    Future<void>(() async {
      if (!ref.mounted) return;
      _startHeading();
      await refreshLocation();
    });
    return const QiblaState();
  }

  // Reads the device position. A permission prompt only appears when
  // [requestPermission] is true (the user tapped "Allow location").
  Future<void> refreshLocation({bool requestPermission = false}) async {
    final run = ++_locationRun;
    try {
      final fix = await ref
          .read(qiblaLocationSourceProvider)
          .locate(requestPermission: requestPermission);
      if (!ref.mounted || run != _locationRun) return;
      final bearing = qiblaBearing(fix.latitude, fix.longitude);
      state = state.copyWith(
        locationStatus: bearing == null
            ? QiblaLocationStatus.unavailable
            : QiblaLocationStatus.ready,
        bearing: bearing,
        clearBearing: bearing == null,
        isApproximate: !fix.isPrecise || fix.accuracyMeters > 5000,
        aligned: false,
      );
      // A permission granted since the last try (or a transient failure) may
      // let the heading work now, so start it again.
      if (state.headingStatus == QiblaHeadingStatus.permissionDenied ||
          state.headingStatus == QiblaHeadingStatus.unavailable) {
        unawaited(_headingSub?.cancel());
        _headingSub = null;
        state = state.copyWith(headingStatus: QiblaHeadingStatus.starting);
        _startHeading();
      }
    } on Object catch (error) {
      if (!ref.mounted || run != _locationRun) return;
      final status = error is DeviceLocationException
          ? switch (error.failure) {
              LocationFailure.servicesDisabled =>
                QiblaLocationStatus.servicesDisabled,
              LocationFailure.permissionDenied =>
                QiblaLocationStatus.permissionDenied,
              LocationFailure.permissionDeniedForever =>
                QiblaLocationStatus.permissionRestricted,
              _ => QiblaLocationStatus.unavailable,
            }
          : QiblaLocationStatus.unavailable;
      // Keep no stale bearing: it may belong to somewhere else.
      state = state.copyWith(
        locationStatus: status,
        clearBearing: true,
        aligned: false,
      );
    }
  }

  void _startHeading() {
    if (_headingSub != null) return;
    _window.clear();
    _headingSub = ref
        .read(headingSourceProvider)
        .watch()
        .listen(_onSample, onError: _onHeadingError);
  }

  void _stopHeading() {
    unawaited(_headingSub?.cancel());
    _headingSub = null;
    _window.clear();
    if (ref.mounted) {
      state = state.copyWith(
        headingStatus: QiblaHeadingStatus.starting,
        clearHeading: true,
        aligned: false,
      );
    }
  }

  void _onSample(HeadingSample sample) {
    if (!ref.mounted) return;
    _window.add(sample.trueHeading);
    if (_window.length > _smoothingWindow) _window.removeAt(0);
    final heading = circularMean(_window);
    if (heading == null) return;
    var next = state.copyWith(
      headingStatus: QiblaHeadingStatus.live,
      heading: heading,
      accuracy: sample.accuracyDegrees,
    );
    // Never claim alignment on a poor heading.
    final turn = next.turnDegrees;
    final aligned =
        turn != null &&
        next.quality != HeadingQuality.poor &&
        nextAligned(wasAligned: state.aligned, errorDegrees: turn);
    next = next.copyWith(aligned: aligned);
    if (aligned && !state.aligned) _buzz();
    state = next;
  }

  void _buzz() {
    final enabled = ref.read(hapticsViewModelProvider).value ?? true;
    if (enabled) ref.read(qiblaHapticProvider)();
  }

  void _onHeadingError(Object error) {
    if (!ref.mounted) return;
    _window.clear();
    state = state.copyWith(
      headingStatus: switch (error is HeadingException ? error.failure : null) {
        HeadingFailure.permissionDenied => QiblaHeadingStatus.permissionDenied,
        HeadingFailure.invalid => QiblaHeadingStatus.invalid,
        _ => QiblaHeadingStatus.unavailable,
      },
      clearHeading: true,
      aligned: false,
    );
  }
}

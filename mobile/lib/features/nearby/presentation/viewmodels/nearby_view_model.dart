import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../location/data/services/device_location_service.dart';
import '../../data/models/nearby_models.dart';
import '../../data/repositories/nearby_repository.dart';
import '../../data/services/nearby_location_source.dart';

enum NearbyPhase { idle, locating, searching, results, empty, problem }

// Everything the screen can explain to the user when a search cannot finish.
enum NearbyProblem {
  permissionDenied,
  permissionDeniedForever,
  servicesDisabled,
  locationTimeout,
  locationUnavailable,
  offline,
  unavailable,
  invalidResponse,
}

class NearbyState {
  const NearbyState({
    this.phase = NearbyPhase.idle,
    this.result,
    this.problem,
    this.isPrecise = true,
  });

  final NearbyPhase phase;

  // The last good result stays here (memory only) while a retry is running.
  final NearbyResult? result;
  final NearbyProblem? problem;
  final bool isPrecise;
}

final nearbyViewModelProvider = NotifierProvider<NearbyViewModel, NearbyState>(
  NearbyViewModel.new,
);

class NearbyViewModel extends Notifier<NearbyState> {
  // Ignore answers from an older search when the user retries.
  int _searchId = 0;

  @override
  NearbyState build() => const NearbyState();

  // Run one search. Permission is only requested because the user tapped.
  Future<void> search() async {
    final id = ++_searchId;
    final previous = state.result;
    state = NearbyState(phase: NearbyPhase.locating, result: previous);
    try {
      final fix = await ref
          .read(nearbyLocationSourceProvider)
          .current(requestPermission: true);
      if (id != _searchId) return;
      state = NearbyState(
        phase: NearbyPhase.searching,
        result: previous,
        isPrecise: fix.isPrecise,
      );
      final result = await ref
          .read(nearbyRepositoryProvider)
          .search(latitude: fix.latitude, longitude: fix.longitude);
      if (id != _searchId) return;
      state = NearbyState(
        phase: result.places.isEmpty ? NearbyPhase.empty : NearbyPhase.results,
        result: result,
        isPrecise: fix.isPrecise,
      );
    } on DeviceLocationException catch (error) {
      _fail(id, previous, switch (error.failure) {
        LocationFailure.permissionDenied => NearbyProblem.permissionDenied,
        LocationFailure.permissionDeniedForever =>
          NearbyProblem.permissionDeniedForever,
        LocationFailure.servicesDisabled => NearbyProblem.servicesDisabled,
        _ => NearbyProblem.locationUnavailable,
      });
    } on TimeoutException {
      _fail(id, previous, NearbyProblem.locationTimeout);
    } on NearbyException catch (error) {
      _fail(id, previous, switch (error.failure) {
        NearbyFailure.offline => NearbyProblem.offline,
        NearbyFailure.unavailable => NearbyProblem.unavailable,
        _ => NearbyProblem.invalidResponse,
      });
    } on Object {
      // Unknown platform errors must not leak coordinates or crash the tab.
      _fail(id, previous, NearbyProblem.locationUnavailable);
    }
  }

  void _fail(int id, NearbyResult? previous, NearbyProblem problem) {
    if (id != _searchId) return;
    state = NearbyState(
      phase: NearbyPhase.problem,
      result: previous,
      problem: problem,
    );
  }
}

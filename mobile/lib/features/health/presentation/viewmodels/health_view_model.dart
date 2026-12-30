import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Import the repository and the object returned by it.
import '../../data/models/health_model.dart';
import '../../data/repositories/health_repository.dart';

// This function stops failed health checks from retrying automatically.
// We want the user to decide when to try again.
Duration? _disableRetry(int retryCount, Object error) {
  return null;
}

// This provider acts as the ViewModel for our health feature.
// It manages the loading, success and error states for our screen.
final healthViewModelProvider = FutureProvider.autoDispose<BackendStatus>((
  ref,
) async {
  // Get the repository that knows how to collect health information.
  final repository = ref.watch(healthRepositoryProvider);

  // Create a cancellation ticket for our network requests.
  final cancelToken = CancelToken();

  // Stop unfinished requests when this provider is no longer needed.
  ref.onDispose(() {
    cancelToken.cancel();
  });

  // Wait for the repository to collect the backend information.
  return repository.getBackendStatus(cancelToken: cancelToken);
}, retry: _disableRetry);

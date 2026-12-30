import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Import the tool that communicates with our backend.
import '../datasources/health_remote_data_source.dart';

// Import the objects used to store health information.
import '../models/health_model.dart';

// Give our ViewModel access to the health repository.
final healthRepositoryProvider = Provider<HealthRepository>((ref) {
  final dataSource = ref.watch(healthRemoteDataSourceProvider);

  return HealthRepository(dataSource);
});

// The repository decides how to collect the information we need.
// Our screen does not need to know which API addresses are involved.
class HealthRepository {
  const HealthRepository(this._dataSource);

  final HealthRemoteDataSource _dataSource;

  // Collect both application health and database readiness.
  Future<BackendStatus> getBackendStatus({CancelToken? cancelToken}) async {
    // First, check whether our Python backend is running.
    final health = await _dataSource.getHealth(cancelToken: cancelToken);

    // Only check the database after the backend answers successfully.
    final readiness = await _dataSource.getReadiness(cancelToken: cancelToken);

    // Put both answers together for our ViewModel.
    return BackendStatus(health: health, readiness: readiness);
  }
}

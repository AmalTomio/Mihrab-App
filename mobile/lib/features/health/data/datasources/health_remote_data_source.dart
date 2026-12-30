// Dio helps our Flutter application send HTTP requests.
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Import our shared HTTP client and response models.
import '../../../../core/network/dio_provider.dart';
import '../models/health_model.dart';

// Give other parts of our app access to the health data source.
final healthRemoteDataSourceProvider = Provider<HealthRemoteDataSource>((ref) {
  // Get the shared Dio client instead of creating a new one.
  final dio = ref.watch(dioProvider);

  return HealthRemoteDataSource(dio);
});

// This class knows how to communicate with our health API.
class HealthRemoteDataSource {
  const HealthRemoteDataSource(this._dio);

  // Keep the HTTP client private to this class.
  final Dio _dio;

  // Ask the backend whether the application is running.
  Future<HealthModel> getHealth({CancelToken? cancelToken}) async {
    // Send a GET request to /api/v1/health.
    final response = await _dio.get<Map<String, dynamic>>(
      'health',
      cancelToken: cancelToken,
    );

    // Make sure the server actually sent information.
    final data = response.data;

    if (data == null) {
      throw const FormatException('Empty health response');
    }

    // Turn the JSON answer into a Dart object.
    return HealthModel.fromJson(data);
  }

  // Ask the backend whether PostgreSQL is available.
  Future<ReadinessModel> getReadiness({CancelToken? cancelToken}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'health/ready',
      cancelToken: cancelToken,

      // Our server intentionally returns 503 when the database is down.
      // We still want to read its answer in that situation.
      options: Options(
        validateStatus: (status) {
          return status == 200 || status == 503;
        },
      ),
    );

    // Reject answers that do not contain the expected information.
    final data = response.data;

    if (data == null) {
      throw const FormatException('Empty readiness response');
    }

    final readiness = ReadinessModel.fromJson(data);

    // Make sure the HTTP code agrees with the server's message.
    if ((response.statusCode == 200) != (readiness.status == 'ok')) {
      throw const FormatException('Inconsistent readiness response');
    }

    return readiness;
  }
}

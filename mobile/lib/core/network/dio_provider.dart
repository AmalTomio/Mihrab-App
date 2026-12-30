import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/logging/logger_provider.dart';

// Create one shared HTTP client for the application.
// This client will help Flutter communicate with our Python backend.
final dioProvider = Provider<Dio>((ref) {
  // Read the shared application logger.
  final logger = ref.watch(loggerProvider);

  // Prepare Dio with the connection settings used by our backend.
  final dio = Dio(
    BaseOptions(
      // All API requests begin with this server address.
      baseUrl: AppConfig.apiBaseUrl,

      // Do not let the application wait forever for the server.
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,

      // Tell the server that our app expects JSON information.
      headers: {'Accept': 'application/json'},
    ),
  );

  // Only record network activity while developing the application.
  // Do not print request bodies, coordinates, passwords or private data.
  if (kDebugMode) {
    dio.interceptors.add(
      InterceptorsWrapper(
        // Record a short message before sending a request.
        onRequest: (options, handler) {
          logger.info('API request: ${options.method}');

          // Allow the request to continue to the server.
          handler.next(options);
        },

        // Record whether the server answered successfully.
        onResponse: (response, handler) {
          logger.info('API response: ${response.statusCode}');

          // Pass the answer to the part of the app that requested it.
          handler.next(response);
        },

        // Record that something went wrong without printing private data.
        onError: (error, handler) {
          logger.warning('API error: ${error.type.name}');

          // Pass the error along so the app can handle it properly.
          handler.next(error);
        },
      ),
    );
  }

  // Close Dio when Riverpod no longer needs this provider.
  // This helps prevent unused network connections from staying open.
  ref.onDispose(() {
    dio.close(force: true);
  });

  // Give other parts of the application access to our HTTP client.
  return dio;
});

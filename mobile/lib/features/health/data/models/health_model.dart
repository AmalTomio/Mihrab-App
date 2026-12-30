// This class describes the answer we receive from the health API.
// Think of it as a form containing information about our backend.
class HealthModel {
  const HealthModel({
    required this.status,
    required this.service,
    required this.version,
    required this.timestamp,
  });

  // The current health status of our backend.
  final String status;

  // The name of the backend application.
  final String service;

  // The version of the backend application.
  final String version;

  // The time when the server created its answer.
  final DateTime timestamp;

  // Turn information received from Python into a Dart object.
  // The factory constructor helps us create the object from JSON.
  factory HealthModel.fromJson(Map<String, dynamic> json) {
    // Reject unexpected answers instead of pretending the server is healthy.
    if (json['status'] != 'ok') {
      throw const FormatException('Invalid health status');
    }

    return HealthModel(
      status: json['status'] as String,
      service: json['service'] as String,
      version: json['version'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

// This class describes whether our database is ready.
class ReadinessModel {
  const ReadinessModel({
    required this.status,
    required this.database,
    required this.timestamp,
  });

  final String status;
  final String database;
  final DateTime timestamp;

  // Convert the database readiness response into a Dart object.
  factory ReadinessModel.fromJson(Map<String, dynamic> json) {
    // Only accept combinations that our backend is expected to return.
    final status = json['status'];
    final database = json['database'];

    final isValid =
        (status == 'ok' && database == 'connected') ||
        (status == 'unavailable' && database == 'unavailable');

    if (!isValid) {
      throw const FormatException('Invalid readiness response');
    }

    return ReadinessModel(
      status: status as String,
      database: database as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

// Combine the two API answers into one object.
// This makes it easier for our screen to display both results together.
class BackendStatus {
  const BackendStatus({required this.health, required this.readiness});

  final HealthModel health;
  final ReadinessModel readiness;

  // Return true only when both the backend and database are working.
  bool get isHealthy =>
      health.status == 'ok' &&
      readiness.status == 'ok' &&
      readiness.database == 'connected';
}

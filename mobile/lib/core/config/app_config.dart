// Keep important application settings together in one place.
// This means we do not need to search through many files to change them.
class AppConfig {
  // Prevent other parts of the app from creating this class.
  // We only need to read the settings stored inside it.
  AppConfig._();

  // The name displayed by our application.
  static const String appName = 'Mihrab';

  // The short message that describes our application.
  static const String tagline = 'Closer to every prayer.';

  // The current version of our mobile application.
  // Keep in step with version in pubspec.yaml (shown in Settings > About).
  static const String appVersion = '1.0.0';

  // The address of our backend server.
  // We can change this when starting the app without changing our code.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8010/api/v1/',
  );

  // Stop waiting if the server takes too long to connect.
  static const Duration connectTimeout = Duration(seconds: 5);

  // Stop waiting if the server takes too long to send its answer.
  static const Duration receiveTimeout = Duration(seconds: 15);
}

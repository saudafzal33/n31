class AppConfig {
  // Configure at build time:
  // flutter run --dart-define=BACKEND_BASE_URL=https://your-api.com
  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );
}

/// Environment and backend integration configuration.
///
/// Switch [useMockBackend] to `false` (or pass `--dart-define=USE_MOCK_API=false`
/// and `--dart-define=API_BASE_URL=https://your-ci4-host.test`) when connecting
/// to Nurradit's CodeIgniter 4 REST API.
class AppConfig {
  AppConfig._();

  static const String appName = 'Travely Translator';
  static const String appVersion = 'v1.0 MVP';

  static const bool useMockBackend = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: true,
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  static const bool useMockMl = bool.fromEnvironment(
    'USE_MOCK_ML',
    defaultValue: false,
  );

  static const Duration apiTimeout = Duration(seconds: 12);
}

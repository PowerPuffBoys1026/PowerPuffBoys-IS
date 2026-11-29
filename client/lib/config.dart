/// App-wide configuration.
///
/// `API_BASE_URL` is the build default and the release-build address. Debug
/// builds auto-discover the API on the device's current LAN after showing the
/// UI; release builds require a reviewed address saved in Server settings.
class AppConfig {
  static const String explicitApiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String localBaseUrl = 'http://localhost:3000/api';

  static final String apiBaseUrl =
      explicitApiBaseUrl.isEmpty ? localBaseUrl : explicitApiBaseUrl;
}

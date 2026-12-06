// lib\utils\app_config.dart

const String _apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://192.168.1.101:3002',
);

class AppConfig {
  AppConfig._();

  static const String baseUrl = _apiBaseUrl;

  static const String itemsEndpoint = '/api/items';
  static const String categoriesEndpoint = '/api/categories';
  static const String locationsEndpoint = '/api/locations';
  static const String uploadEndpoint = '/api/upload';
}

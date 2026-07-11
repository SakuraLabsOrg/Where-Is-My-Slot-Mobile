enum AppEnvironment { development, staging, production }

class EnvConfig {
  final AppEnvironment environment;
  final String baseUrl;
  final String googleMapsKeyAndroid;
  final String googleMapsKeyIos;
  final Duration connectionTimeout;
  final Duration receiveTimeout;

  EnvConfig({
    required this.environment,
    required this.baseUrl,
    required this.googleMapsKeyAndroid,
    required this.googleMapsKeyIos,
    this.connectionTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 15),
  });

  static EnvConfig? _instance;

  static EnvConfig get instance {
    if (_instance == null) {
      throw StateError('EnvConfig not initialized. Call EnvConfig.initialize() first.');
    }
    return _instance!;
  }

  static void initialize(AppEnvironment env) {
    String baseUrl;
    switch (env) {
      case AppEnvironment.development:
        baseUrl = 'http://127.0.0.1:3000';
        break;
      case AppEnvironment.staging:
        baseUrl = 'https://staging-api.whereismyslot.com';
        break;
      case AppEnvironment.production:
        baseUrl = 'https://api.whereismyslot.com';
        break;
    }

    const mapKeyAndroid = String.fromEnvironment('ENV_GOOGLE_MAPS_KEY_ANDROID', defaultValue: '');
    const mapKeyIos = String.fromEnvironment('ENV_GOOGLE_MAPS_KEY_IOS', defaultValue: '');

    _instance = EnvConfig(
      environment: env,
      baseUrl: baseUrl,
      googleMapsKeyAndroid: mapKeyAndroid,
      googleMapsKeyIos: mapKeyIos,
    );
  }
}


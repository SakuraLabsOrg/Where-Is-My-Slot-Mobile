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

  // ---------------------------------------------------------------------------
  // Convenience getters
  // ---------------------------------------------------------------------------
  bool get isDevelopment => environment == AppEnvironment.development;
  bool get isStaging => environment == AppEnvironment.staging;
  bool get isProduction => environment == AppEnvironment.production;

  static EnvConfig? _instance;

  static EnvConfig get instance {
    if (_instance == null) {
      throw StateError(
          'EnvConfig not initialized. Call EnvConfig.initialize() first.');
    }
    return _instance!;
  }

  /// Call once in [main()] before anything else.
  ///
  /// To switch environments, change the [env] argument:
  ///   • [AppEnvironment.development] → https://api.whereslot.shamveelp.xyz/api/v1
  ///   • [AppEnvironment.staging]     → staging placeholder
  ///   • [AppEnvironment.production]  → production placeholder (not ready yet)
  static void initialize(AppEnvironment env) {
    String baseUrl;
    switch (env) {
      case AppEnvironment.development:
        // ✅ Real development server — no local server needed
        baseUrl = 'https://api.whereslot.shamveelp.xyz/api/v1';
        break;
      case AppEnvironment.staging:
        baseUrl = 'https://staging-api.whereismyslot.com/api/v1';
        break;
      case AppEnvironment.production:
        // 🚧 Not ready yet — update when production is deployed
        baseUrl = 'https://api.whereismyslot.com/api/v1';
        break;
    }

    const mapKeyAndroid =
        String.fromEnvironment('ENV_GOOGLE_MAPS_KEY_ANDROID', defaultValue: '');
    const mapKeyIos =
        String.fromEnvironment('ENV_GOOGLE_MAPS_KEY_IOS', defaultValue: '');

    _instance = EnvConfig(
      environment: env,
      baseUrl: baseUrl,
      googleMapsKeyAndroid: mapKeyAndroid,
      googleMapsKeyIos: mapKeyIos,
    );
  }
}



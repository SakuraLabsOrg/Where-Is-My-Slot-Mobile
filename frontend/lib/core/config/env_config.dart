enum AppEnvironment { development, staging, production }

class EnvConfig {
  final AppEnvironment environment;
  final String baseUrl;
  final Duration connectionTimeout;
  final Duration receiveTimeout;

  EnvConfig({
    required this.environment,
    required this.baseUrl,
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
        // Use 10.0.2.2 for Android emulator if needed, or localhost/127.0.0.1 for iOS simulator.
        // Let's use 127.0.0.1 by default, but allow overrides or standard dev endpoints.
        baseUrl = 'http://127.0.0.1:3000';
        break;
      case AppEnvironment.staging:
        baseUrl = 'https://staging-api.whereismyslot.com';
        break;
      case AppEnvironment.production:
        baseUrl = 'https://api.whereismyslot.com';
        break;
    }

    _instance = EnvConfig(
      environment: env,
      baseUrl: baseUrl,
    );
  }
}

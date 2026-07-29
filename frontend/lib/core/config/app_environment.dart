enum AppEnvironmentMode {
  mock,
  development,
  staging,
  production,
}

class AppEnvironment {
  static AppEnvironmentMode current = AppEnvironmentMode.mock;

  static bool get isMock => current == AppEnvironmentMode.mock;
  static bool get isDev => current == AppEnvironmentMode.development;
  static bool get isStaging => current == AppEnvironmentMode.staging;
  static bool get isProd => current == AppEnvironmentMode.production;
}

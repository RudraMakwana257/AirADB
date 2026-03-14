enum AppEnvironment { development, staging, production }

class AppConfig {
  final AppEnvironment environment;
  final String apiBaseUrl;
  final bool enableDetailedLogging;
  final bool enableAnalytics;
  final bool useMockData;

  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.enableDetailedLogging,
    required this.enableAnalytics,
    required this.useMockData,
  });

  static AppConfig? _instance;
  static AppConfig get instance => _instance!;

  static void initialize(AppEnvironment env) {
    switch (env) {
      case AppEnvironment.development:
        _instance = const AppConfig(
          environment: AppEnvironment.development,
          apiBaseUrl: 'http://localhost:3000',
          enableDetailedLogging: true,
          enableAnalytics: false,
          useMockData: true,
        );
        break;
      case AppEnvironment.production:
        _instance = const AppConfig(
          environment: AppEnvironment.production,
          apiBaseUrl: 'https://airadb.utilityhub.site/api',
          enableDetailedLogging: false,
          enableAnalytics: true,
          useMockData: false,
        );
        break;
      case AppEnvironment.staging:
        _instance = const AppConfig(
          environment: AppEnvironment.staging,
          apiBaseUrl: 'https://airadb.utilityhub.site/staging/api',
          enableDetailedLogging: true,
          enableAnalytics: true,
          useMockData: false,
        );
        break;
    }
  }

  bool get isProduction => environment == AppEnvironment.production;
  bool get isDevelopment => environment == AppEnvironment.development;
}

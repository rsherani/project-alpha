class AppConfig {
  AppConfig._();

  static const String appName = "Project Alpha";

  static const String version = "1.0.0";

  static const bool debug = true;

  static const Duration apiTimeout =
      Duration(seconds: 15);

  static const Duration refreshInterval =
      Duration(minutes: 5);

  static const String defaultCurrency = "USD";

  static const String defaultLanguage = "en";

  static const bool enableNotifications = true;

  static const bool enableAnalytics = true;

  static const bool enableLogging = true;

  static const bool enableAiEngine = true;

  static const bool enableAutoRefresh = true;
}
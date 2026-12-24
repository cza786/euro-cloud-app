/// Application environment and feature configuration.
abstract final class AppConfig {
  static const bool useMockData = true;
  static const String baseUrl = 'https://api.eurocloud.app/v1';
  static const String appName = 'EUROCLOUD';
  static const String appSubtitle = 'Cloud Financial ERP & Remittance';
  static const String appVersion = '4.2.0';
  static const String buildNumber = '2026.12';
  static const String cloudPlatform = 'Microsoft Azure Multi-Tenant SaaS';
  static const String defaultBranch = 'Aleppo HQ • USD';
  static const int pinLength = 6;
  static const String demoPin = '123456';
  static const String demoMfaCode = '654321';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}

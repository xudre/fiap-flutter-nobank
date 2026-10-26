import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'app_environment.dart';
import 'config_policy.dart';
export 'app_environment.dart';

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    this.enableTestScenarios = false,
    this.enableTelemetry = false,
    this.scenario,
  });
  final AppEnvironment environment;
  final String apiBaseUrl;
  final bool enableTestScenarios;
  final bool enableTelemetry;
  final String? scenario;
  String get storageNamespace => environment.name;

  factory AppConfig.fromEnvironment() {
    const name = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    final environment = AppEnvironment.values.byName(name);
    const url = String.fromEnvironment('API_BASE_URL');
    const scenarios = bool.fromEnvironment('ENABLE_TEST_SCENARIOS');
    const telemetry = bool.fromEnvironment('ENABLE_TELEMETRY');
    const scenario = String.fromEnvironment('SCENARIO');
    final config = AppConfig(
      environment: environment,
      apiBaseUrl: url.isEmpty && environment == AppEnvironment.dev
          ? 'http://localhost:8080/v1'
          : url,
      enableTestScenarios: scenarios,
      enableTelemetry: telemetry,
      scenario: scenario.isEmpty ? null : scenario,
    );
    config.validate(nativeFlavor: kIsWeb ? null : appFlavor);
    return config;
  }

  void validate({String? nativeFlavor}) => validateConfig(
    environment: environment,
    apiBaseUrl: apiBaseUrl,
    enableTestScenarios: enableTestScenarios,
    scenario: scenario,
    nativeFlavor: nativeFlavor,
  );

  String? scenarioFor(Uri location) {
    if (!enableTestScenarios) return null;
    final value = scenario ?? location.queryParameters['scenario'];
    return {'offline', 'error', 'slow', 'empty'}.contains(value) ? value : null;
  }
}

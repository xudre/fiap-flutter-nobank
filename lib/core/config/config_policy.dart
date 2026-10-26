import 'app_environment.dart';

void validateConfig({
  required AppEnvironment environment,
  required String apiBaseUrl,
  required bool enableTestScenarios,
  String? scenario,
  String? nativeFlavor,
}) {
  if (nativeFlavor != null && nativeFlavor != environment.name) {
    throw StateError('Flavor e APP_ENV devem indicar o mesmo ambiente.');
  }
  final uri = Uri.tryParse(apiBaseUrl);
  if (uri == null ||
      !uri.hasAuthority ||
      uri.host.isEmpty ||
      !{'http', 'https'}.contains(uri.scheme) ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment) {
    throw StateError(
      'API_BASE_URL deve ser uma URL HTTP válida sem credenciais.',
    );
  }
  if (environment != AppEnvironment.dev &&
      (uri.scheme != 'https' ||
          {'localhost', '127.0.0.1', '10.0.2.2', '::1'}.contains(uri.host) ||
          uri.host.endsWith('.invalid'))) {
    throw StateError('Homolog e prod exigem um endpoint HTTPS acessível.');
  }
  if (environment == AppEnvironment.prod &&
      (enableTestScenarios || scenario != null)) {
    throw StateError('Prod não aceita cenários de teste.');
  }
  if (!enableTestScenarios && scenario != null) {
    throw StateError('SCENARIO exige ENABLE_TEST_SCENARIOS=true.');
  }
  if (scenario != null &&
      !{'offline', 'error', 'slow', 'empty'}.contains(scenario)) {
    throw StateError('Cenário de teste desconhecido.');
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/core/config/app_config.dart';
import 'package:nobank_app/core/storage/namespaced_preferences_store.dart';
import 'package:nobank_app/core/storage/preferences_store.dart';

void main() {
  AppConfig config(AppEnvironment env, String url, {bool scenarios = false}) =>
      AppConfig(
        environment: env,
        apiBaseUrl: url,
        enableTestScenarios: scenarios,
      );

  test('prod rejeita HTTP, localhost e endereço de exemplo', () {
    for (final url in [
      'http://api.test/v1',
      'https://localhost/v1',
      'https://api.example.invalid/v1',
    ]) {
      expect(
        () => config(AppEnvironment.prod, url).validate(),
        throwsStateError,
      );
    }
  });
  test('prod rejeita cenários e divergência do flavor', () {
    final prod = config(AppEnvironment.prod, 'https://api.test/v1');
    expect(() => prod.validate(nativeFlavor: 'dev'), throwsStateError);
    expect(
      () => config(
        AppEnvironment.prod,
        'https://api.test/v1',
        scenarios: true,
      ).validate(),
      throwsStateError,
    );
    expect(
      prod.scenarioFor(Uri.parse('https://app.test/?scenario=error')),
      isNull,
    );
  });
  test('dev permite cenário explicitamente habilitado', () {
    final dev = config(
      AppEnvironment.dev,
      'http://localhost:8080/v1',
      scenarios: true,
    );
    dev.validate(nativeFlavor: 'dev');
    expect(
      dev.scenarioFor(Uri.parse('http://localhost/?scenario=slow')),
      'slow',
    );
    expect(
      dev.scenarioFor(Uri.parse('http://localhost/?scenario=other')),
      isNull,
    );
  });
  test('rejeita URL com credenciais ou parâmetros', () {
    for (final url in [
      'https://user:secret@api.test/v1',
      'https://api.test/?key=1',
    ]) {
      expect(
        () => config(AppEnvironment.dev, url).validate(),
        throwsStateError,
      );
    }
  });
  test('preferências não vazam entre ambientes', () async {
    final store = MemoryPreferencesStore();
    final dev = NamespacedPreferencesStore(store, 'dev');
    final homolog = NamespacedPreferencesStore(store, 'homolog');
    await dev.writeBool('session_authenticated', true);
    expect(await dev.readBool('session_authenticated'), isTrue);
    expect(await homolog.readBool('session_authenticated'), isNull);
    await homolog.writeBool('session_authenticated', false);
    expect(await dev.readBool('session_authenticated'), isTrue);
  });
  test('a consulta de cenário precede a rota Web', () {
    final dev = config(
      AppEnvironment.dev,
      'http://localhost:8080/v1',
      scenarios: true,
    );
    expect(
      dev.scenarioFor(Uri.parse('http://localhost/?scenario=offline#/home')),
      'offline',
    );
    expect(
      dev.scenarioFor(Uri.parse('http://localhost/#/home?scenario=offline')),
      isNull,
    );
  });
  test('homolog rejeita HTTP e aceita uma URL HTTPS sem testar a rede', () {
    expect(
      () => config(AppEnvironment.homolog, 'http://api.test/v1').validate(),
      throwsStateError,
    );
    config(
      AppEnvironment.homolog,
      'https://api.test/v1',
    ).validate(nativeFlavor: 'homolog');
  });
}

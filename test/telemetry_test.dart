import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/core/config/app_config.dart';
import 'package:nobank_app/core/observability/app_telemetry.dart';
import 'package:nobank_app/core/observability/safe_telemetry.dart';
import 'package:nobank_app/core/observability/telemetry_bootstrap.dart';

class UnavailableTelemetry implements AppTelemetry {
  @override
  Future<void> event(AppEvent event) async => throw StateError('indisponível');
  @override
  Future<void> failure(
    String category,
    StackTrace stack, {
    bool fatal = false,
  }) async => throw StateError('indisponível');
}

void main() {
  test('coleta desabilitada não exige Firebase', () async {
    final telemetry = await createTelemetry(
      const AppConfig(
        environment: AppEnvironment.dev,
        apiBaseUrl: 'http://localhost:8080/v1',
      ),
    );
    expect(telemetry, isA<DisabledTelemetry>());
  });
  test('não anuncia coleta quando o provedor não está configurado', () async {
    expect(
      createTelemetry(
        const AppConfig(
          environment: AppEnvironment.homolog,
          apiBaseUrl: 'https://api.test/v1',
          enableTelemetry: true,
        ),
      ),
      throwsStateError,
    );
  });
  test('falha de telemetria não propaga para a operação principal', () async {
    final safe = SafeTelemetry(UnavailableTelemetry());
    await safe.event(AppEvent.pixCompleted);
    await safe.failure('StateError', StackTrace.current);
  });
  test('registro de eventos usa vocabulário fechado', () async {
    final sink = RecordingTelemetry();
    await SafeTelemetry(sink).event(AppEvent.pixCompleted);
    expect(sink.events, [AppEvent.pixCompleted]);
    expect(sink.failures, isEmpty);
  });
  test('o diagnóstico local fica restrito a dev', () async {
    for (final env in [AppEnvironment.homolog, AppEnvironment.prod]) {
      final result = await createTelemetry(
        AppConfig(environment: env, apiBaseUrl: 'https://api.test/v1'),
      );
      expect(result, isA<DisabledTelemetry>());
    }
  });
}

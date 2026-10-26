import 'app_telemetry.dart';

class SafeTelemetry implements AppTelemetry {
  const SafeTelemetry(this._delegate);
  final AppTelemetry _delegate;

  @override
  Future<void> event(AppEvent event) async {
    try {
      await _delegate.event(event);
    } catch (_) {
      // A coleta opcional não altera o comportamento principal.
    }
  }

  @override
  Future<void> failure(
    String category,
    StackTrace stack, {
    bool fatal = false,
  }) async {
    try {
      await _delegate.failure(category, stack, fatal: fatal);
    } catch (_) {
      // Evita que a falha de reporte produza um novo ciclo de erros.
    }
  }
}

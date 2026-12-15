import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import 'app_telemetry.dart';

Future<AppTelemetry> createTelemetry(AppConfig config) async {
  if (config.environment == AppEnvironment.dev &&
      !config.enableTelemetry &&
      const bool.fromEnvironment('TRACE_LOCAL')) {
    return const LocalTelemetry();
  }
  if (!config.enableTelemetry) return const DisabledTelemetry();
  throw StateError(
    'Instale e configure o módulo Firebase antes de habilitar a telemetria.',
  );
}

class LocalTelemetry implements AppTelemetry {
  const LocalTelemetry();
  @override
  Future<void> event(AppEvent event) async {
    debugPrint('NoBank | evento | ${event.name}');
  }

  @override
  Future<void> failure(
    String category,
    StackTrace stack, {
    bool fatal = false,
  }) async {
    debugPrint(fatal ? 'NoBank | falha fatal' : 'NoBank | falha recuperável');
  }
}

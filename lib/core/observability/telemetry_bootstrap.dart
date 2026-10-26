import '../config/app_config.dart';
import 'app_telemetry.dart';

Future<AppTelemetry> createTelemetry(AppConfig config) async {
  if (!config.enableTelemetry) return const DisabledTelemetry();
  throw StateError(
    'Instale e configure o módulo Firebase antes de habilitar a telemetria.',
  );
}

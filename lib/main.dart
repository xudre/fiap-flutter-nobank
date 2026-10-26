import 'dart:async';
import 'package:flutter/material.dart';
import 'app.dart';
import 'app_dependencies.dart';
import 'core/config/app_config.dart';
import 'core/observability/app_telemetry.dart';
import 'core/observability/error_reporting.dart';
import 'core/observability/safe_telemetry.dart';
import 'core/observability/telemetry_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  final telemetry = SafeTelemetry(await createTelemetry(config));
  installErrorReporting(telemetry);
  final dependencies = await AppDependencies.production(
    config: config,
    telemetry: telemetry,
  );
  unawaited(telemetry.event(AppEvent.appStarted));
  runApp(NoBankApp(dependencies: dependencies));
}

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'app_telemetry.dart';

void installErrorReporting(AppTelemetry telemetry) {
  FlutterError.onError = (details) {
    if (kDebugMode) FlutterError.presentError(details);
    unawaited(
      telemetry.failure(
        details.exception.runtimeType.toString(),
        details.stack ?? StackTrace.current,
      ),
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(
      telemetry.failure(error.runtimeType.toString(), stack, fatal: true),
    );
    return true;
  };
}

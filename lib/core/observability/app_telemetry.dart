enum AppEvent {
  appStarted,
  loginSucceeded,
  logout,
  pixCompleted,
  pixRejected,
  pixUnknown,
}

abstract interface class AppTelemetry {
  Future<void> event(AppEvent event);
  Future<void> failure(String category, StackTrace stack, {bool fatal = false});
}

class DisabledTelemetry implements AppTelemetry {
  const DisabledTelemetry();
  @override
  Future<void> event(AppEvent event) async {}
  @override
  Future<void> failure(
    String category,
    StackTrace stack, {
    bool fatal = false,
  }) async {}
}

class RecordingTelemetry implements AppTelemetry {
  final List<AppEvent> events = [];
  final List<String> failures = [];
  @override
  Future<void> event(AppEvent event) async => events.add(event);
  @override
  Future<void> failure(
    String category,
    StackTrace stack, {
    bool fatal = false,
  }) async {
    failures.add('$category:$fatal');
  }
}

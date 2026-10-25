import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/core/storage/preferences_store.dart';
import 'package:nobank_app/features/notifications/domain/app_notification.dart';
import 'package:nobank_app/features/notifications/domain/notification_service.dart';
import 'package:nobank_app/features/notifications/presentation/notification_permission_gate.dart';

class _Service implements NotificationService {
  int requests = 0;
  NotificationPermission status = NotificationPermission.undecided;
  @override
  NotificationPermission get permission => status;
  @override
  Future<NotificationPermission> requestPermission() async {
    requests++;
    return status = NotificationPermission.granted;
  }

  @override
  Future<void> show(AppNotification item) async {}
}

void main() {
  testWidgets('solicita permissão somente pelo clique e não repete a oferta', (
    tester,
  ) async {
    final service = _Service();
    final preferences = MemoryPreferencesStore();
    final navigator = GlobalKey<NavigatorState>();
    Widget host() => MaterialApp(
      navigatorKey: navigator,
      home: NotificationPermissionGate(
        service: service,
        preferences: preferences,
        navigatorKey: navigator,
        child: const Scaffold(body: Text('Conteúdo')),
      ),
    );
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    expect(find.text('Receber notificações?'), findsOneWidget);
    expect(service.requests, 0);
    await tester.tap(find.text('Ativar notificações'));
    await tester.pumpAndSettle();
    expect(service.requests, 1);
    expect(await preferences.readBool('notification_prompt_seen'), isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    expect(find.text('Receber notificações?'), findsNothing);
  });

  testWidgets('recusa do navegador dispensa nova oferta', (tester) async {
    final service = _Service()..status = NotificationPermission.denied;
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: NotificationPermissionGate(
          service: service,
          preferences: MemoryPreferencesStore(),
          navigatorKey: navigator,
          child: const Scaffold(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Receber notificações?'), findsNothing);
    expect(service.requests, 0);
  });
}

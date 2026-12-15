import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:nobank_app/app.dart';
import 'package:nobank_app/features/notifications/application/notifications_controller.dart';
import 'package:nobank_app/features/notifications/domain/app_notification.dart';

void main() {
  for (final origin in ['notificacoes', 'extrato', 'direto', 'desconhecida']) {
    testWidgets('Voltar dos detalhes via $origin', (tester) async {
      tester.view.physicalSize = const Size(430, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const NoBankApp());
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pump(const Duration(milliseconds: 750));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(BottomNavigationBar));
      final router = GoRouter.of(context);
      if (origin == 'notificacoes') {
        final controller = context.read<NotificationsController>();
        await controller.add(
          AppNotification(
            id: 'evento',
            kind: NotificationKind.received,
            body: 'Transferência de teste',
            createdAt: DateTime.now(),
            transactionId: 'TX-001',
          ),
        );
        router.go('/notificacoes');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Transferência de teste'));
      } else if (origin == 'extrato') {
        router.go('/extrato');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Salário').first);
      } else {
        router.go(
          '/extrato/TX-001${origin == 'direto' ? '' : '?origem=outra'}',
        );
      }
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/extrato/TX-001');
      await tester.tap(find.byTooltip('Voltar'));
      await tester.pumpAndSettle();
      expect(
        router.state.uri.path,
        origin == 'notificacoes' ? '/notificacoes' : '/extrato',
      );
    });
  }
}

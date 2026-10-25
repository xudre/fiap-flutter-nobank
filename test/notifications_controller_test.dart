import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/core/storage/cache_store.dart';
import 'package:nobank_app/features/notifications/application/notifications_controller.dart';
import 'package:nobank_app/features/notifications/data/notification_repository.dart';
import 'package:nobank_app/features/notifications/domain/app_notification.dart';
import 'package:nobank_app/features/notifications/domain/notification_service.dart';

class _Service implements NotificationService {
  int deliveries = 0;
  @override
  NotificationPermission get permission => NotificationPermission.granted;
  @override
  Future<NotificationPermission> requestPermission() async => permission;
  @override
  Future<void> show(AppNotification item) async {
    deliveries++;
  }
}

void main() {
  test(
    'deduplica eventos concorrentes e restaura a leitura sem novo alerta',
    () async {
      final repository = NotificationRepository(MemoryCacheStore());
      final service = _Service();
      final controller = NotificationsController(repository, service);
      await controller.load();
      final item = AppNotification(
        id: 'event-1',
        kind: NotificationKind.sent,
        body: 'Valor fictício',
        createdAt: DateTime.utc(2026, 10, 25),
      );
      await Future.wait([controller.add(item), controller.add(item)]);
      expect(controller.items, hasLength(1));
      expect(service.deliveries, 1);
      expect(controller.unreadCount, 1);
      await controller.markRead(null);
      final restored = NotificationsController(repository, service);
      await restored.load();
      expect(restored.unreadCount, 0);
      expect(restored.items, hasLength(1));
      expect(service.deliveries, 1);
      controller.dispose();
      restored.dispose();
    },
  );
}

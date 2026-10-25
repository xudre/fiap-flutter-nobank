import 'app_notification.dart';

enum NotificationPermission { unsupported, undecided, granted, denied }

abstract interface class NotificationService {
  NotificationPermission get permission;
  Future<NotificationPermission> requestPermission();
  Future<void> show(AppNotification notification);
}

class SilentNotificationService implements NotificationService {
  const SilentNotificationService();
  @override
  NotificationPermission get permission => NotificationPermission.unsupported;
  @override
  Future<NotificationPermission> requestPermission() async => permission;
  @override
  Future<void> show(AppNotification notification) async {}
}

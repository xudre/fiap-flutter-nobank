import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as local;
import '../domain/app_notification.dart';
import '../domain/notification_service.dart';
import 'native_notification_permission.dart';

class NativeNotificationService implements NotificationService {
  NativeNotificationService._(this._plugin, this._permission);
  final local.FlutterLocalNotificationsPlugin _plugin;
  final NativeNotificationPermission _permission;

  static Future<NativeNotificationService> create() async {
    final plugin = local.FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const local.InitializationSettings(
        android: local.AndroidInitializationSettings('ic_notification'),
        iOS: local.DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    final permission = NativeNotificationPermission(plugin);
    await permission.refresh();
    return NativeNotificationService._(plugin, permission);
  }

  @override
  NotificationPermission get permission => _permission.state;
  @override
  Future<NotificationPermission> requestPermission() =>
      _permission.requestPermission();

  @override
  Future<void> show(AppNotification notification) async {
    await _permission.refresh();
    if (permission != NotificationPermission.granted) return;
    var id = 0;
    for (final unit in notification.id.codeUnits) {
      id = (id * 31 + unit) & 0x7fffffff;
    }
    await _plugin.show(
      id: id,
      title: notification.title,
      body: 'Abra a central para consultar o evento simulado.',
      notificationDetails: const local.NotificationDetails(
        android: local.AndroidNotificationDetails(
          'nobank_events',
          'Eventos do NoBank',
          importance: local.Importance.defaultImportance,
        ),
        iOS: local.DarwinNotificationDetails(),
      ),
    );
  }
}

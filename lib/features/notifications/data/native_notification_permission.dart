import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as local;
import '../domain/notification_service.dart';

class NativeNotificationPermission {
  NativeNotificationPermission(this.plugin);
  final local.FlutterLocalNotificationsPlugin plugin;
  NotificationPermission state = NotificationPermission.undecided;
  bool _asked = false;

  Future<void> refresh() async {
    final android = plugin
        .resolvePlatformSpecificImplementation<
          local.AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = plugin
        .resolvePlatformSpecificImplementation<
          local.IOSFlutterLocalNotificationsPlugin
        >();
    final enabled = android != null
        ? await android.areNotificationsEnabled() == true
        : (await ios?.checkPermissions())?.isEnabled == true;
    state = enabled
        ? NotificationPermission.granted
        : (_asked
              ? NotificationPermission.denied
              : NotificationPermission.undecided);
  }

  Future<NotificationPermission> requestPermission() async {
    _asked = true;
    final android = plugin
        .resolvePlatformSpecificImplementation<
          local.AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = plugin
        .resolvePlatformSpecificImplementation<
          local.IOSFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      await android.requestNotificationsPermission();
    } else {
      await ios?.requestPermissions(alert: true, badge: true, sound: true);
    }
    await refresh();
    return state;
  }
}

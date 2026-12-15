import 'package:flutter/foundation.dart';
import '../domain/notification_service.dart';
import 'browser_notification_service.dart' as browser;
import 'native_notification_service.dart';

Future<NotificationService> createPlatformNotificationService() async {
  if (kIsWeb) return browser.createNotificationService();
  if (defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS) {
    try {
      return await NativeNotificationService.create();
    } catch (_) {
      return const SilentNotificationService();
    }
  }
  return const SilentNotificationService();
}

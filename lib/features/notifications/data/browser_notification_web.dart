import 'dart:js_interop';
import '../domain/app_notification.dart';
import '../domain/notification_service.dart';

@JS('globalThis.Notification')
external JSFunction? get _notificationApi;
@JS('globalThis.isSecureContext')
external bool get _isSecureContext;

@JS('Notification')
extension type _BrowserNotification._(JSObject _) implements JSObject {
  external _BrowserNotification(String title, _Options options);
  external static String get permission;
  external static JSPromise<JSString> requestPermission();
}

extension type _Options._(JSObject _) implements JSObject {
  external factory _Options({String body, String tag});
}

class BrowserNotificationService implements NotificationService {
  @override
  NotificationPermission get permission {
    if (_notificationApi == null || !_isSecureContext) {
      return NotificationPermission.unsupported;
    }
    return switch (_BrowserNotification.permission) {
      'granted' => NotificationPermission.granted,
      'denied' => NotificationPermission.denied,
      _ => NotificationPermission.undecided,
    };
  }

  @override
  Future<NotificationPermission> requestPermission() async {
    if (permission == NotificationPermission.undecided) {
      await _BrowserNotification.requestPermission().toDart;
    }
    return permission;
  }

  @override
  Future<void> show(AppNotification notification) async {
    if (permission != NotificationPermission.granted) return;
    _BrowserNotification(
      notification.title,
      _Options(body: notification.body, tag: notification.id),
    );
  }
}

NotificationService createNotificationService() => BrowserNotificationService();

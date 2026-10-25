import 'dart:convert';
import '../../../core/storage/cache_store.dart';
import '../domain/app_notification.dart';

class NotificationRepository {
  NotificationRepository(this._store);
  final CacheStore _store;
  static const _key = 'notifications_v1';

  Future<List<AppNotification>> load() async {
    final value = await _store.read(_key);
    if (value == null) return [];
    final json = jsonDecode(value) as List<dynamic>;
    return json
        .map(
          (item) =>
              AppNotification.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<void> save(List<AppNotification> items) => _store.write(
    _key,
    jsonEncode(items.map((item) => item.toJson()).toList()),
  );
}

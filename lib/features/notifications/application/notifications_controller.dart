import 'package:flutter/foundation.dart';
import '../data/notification_repository.dart';
import '../domain/app_notification.dart';
import '../domain/notification_service.dart';

class NotificationsController extends ChangeNotifier {
  NotificationsController(this._repository, this._service);
  final NotificationRepository _repository;
  final NotificationService _service;
  List<AppNotification> _items = const [];
  Future<void> _queue = Future.value();
  bool _disposed = false;
  String? errorMessage;

  List<AppNotification> get items => _items;
  int get unreadCount => _items.where((item) => !item.isRead).length;

  Future<void> load() => _enqueue(() async {
    _items = List.unmodifiable(await _repository.load());
  });

  Future<void> add(AppNotification item) => _enqueue(() async {
    if (_items.any((existing) => existing.id == item.id)) return;
    final updated = [item, ..._items];
    await _repository.save(updated);
    _items = List.unmodifiable(updated);
    try {
      await _service.show(item);
    } catch (_) {
      // O registro interno independe da entrega pelo navegador.
    }
  });

  Future<void> markRead(String? id) => _enqueue(() async {
    final updated = _items
        .map((item) => id == null || item.id == id ? item.read() : item)
        .toList();
    await _repository.save(updated);
    _items = List.unmodifiable(updated);
  });

  Future<void> _enqueue(Future<void> Function() action) {
    _queue = _queue.then((_) async {
      try {
        await action();
        errorMessage = null;
      } catch (_) {
        errorMessage = 'Não foi possível salvar as notificações.';
      }
      if (!_disposed) notifyListeners();
    });
    return _queue;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

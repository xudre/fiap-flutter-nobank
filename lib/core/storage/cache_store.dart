import 'package:hive_ce_flutter/hive_flutter.dart';

abstract interface class CacheStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class HiveCacheStore implements CacheStore {
  HiveCacheStore._(this._box);

  final Box<String> _box;

  static Future<HiveCacheStore> open({String namespace = 'dev'}) async {
    await Hive.initFlutter();
    final box = await Hive.openBox<String>('nobank_cache_$namespace');
    return HiveCacheStore._(box);
  }

  @override
  Future<String?> read(String key) async => _box.get(key);

  @override
  Future<void> write(String key, String value) => _box.put(key, value);
}

class MemoryCacheStore implements CacheStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }
}

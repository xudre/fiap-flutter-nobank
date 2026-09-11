import 'package:shared_preferences/shared_preferences.dart';

abstract interface class PreferencesStore {
  Future<bool?> readBool(String key);
  Future<void> writeBool(String key, bool value);
}

class SharedPreferencesStore implements PreferencesStore {
  SharedPreferencesStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  Future<bool?> readBool(String key) => _preferences.getBool(key);

  @override
  Future<void> writeBool(String key, bool value) async {
    await _preferences.setBool(key, value);
  }
}

class MemoryPreferencesStore implements PreferencesStore {
  MemoryPreferencesStore([Map<String, bool>? values]) : _values = {...?values};

  final Map<String, bool> _values;

  @override
  Future<bool?> readBool(String key) async => _values[key];

  @override
  Future<void> writeBool(String key, bool value) async {
    _values[key] = value;
  }
}

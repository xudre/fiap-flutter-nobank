import 'preferences_store.dart';

class NamespacedPreferencesStore implements PreferencesStore {
  const NamespacedPreferencesStore(this._delegate, this.namespace);
  final PreferencesStore _delegate;
  final String namespace;

  @override
  Future<bool?> readBool(String key) => _delegate.readBool('$namespace.$key');

  @override
  Future<void> writeBool(String key, bool value) =>
      _delegate.writeBool('$namespace.$key', value);
}

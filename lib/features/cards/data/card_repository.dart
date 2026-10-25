import '../../../core/storage/preferences_store.dart';

class CardRepository {
  CardRepository(this._preferences);
  final PreferencesStore _preferences;
  static const _frozenKey = 'virtual_card_frozen';
  Future<bool> loadFrozen() async =>
      await _preferences.readBool(_frozenKey) ?? false;
  Future<void> saveFrozen(bool frozen) =>
      _preferences.writeBool(_frozenKey, frozen);
}

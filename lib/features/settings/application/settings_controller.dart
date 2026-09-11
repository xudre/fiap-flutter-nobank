import 'package:flutter/material.dart';

import '../../../core/storage/preferences_store.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(
    this._preferences, {
    bool initiallyDark = false,
    bool initiallyHideBalance = false,
  }) : _themeMode = initiallyDark ? ThemeMode.dark : ThemeMode.light,
       _hideBalance = initiallyHideBalance;

  final PreferencesStore _preferences;
  ThemeMode _themeMode;
  bool _hideBalance;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get hideBalance => _hideBalance;

  void toggleTheme() {
    _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    _preferences.writeBool('dark_mode', isDarkMode);
    notifyListeners();
  }

  void setHideBalance(bool value) {
    if (_hideBalance == value) return;
    _hideBalance = value;
    _preferences.writeBool('hide_balance', value);
    notifyListeners();
  }
}

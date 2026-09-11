import 'package:flutter/foundation.dart';

import '../../../core/storage/preferences_store.dart';

class SessionController extends ChangeNotifier {
  SessionController(this._preferences, {bool initiallyAuthenticated = false})
    : _isAuthenticated = initiallyAuthenticated;

  final PreferencesStore _preferences;
  bool _isAuthenticated;

  bool get isAuthenticated => _isAuthenticated;

  Future<void> login() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    _isAuthenticated = true;
    await _preferences.writeBool('session_authenticated', true);
    notifyListeners();
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    await _preferences.writeBool('session_authenticated', false);
    notifyListeners();
  }
}

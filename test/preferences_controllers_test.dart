import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/core/storage/preferences_store.dart';
import 'package:nobank_app/features/auth/application/session_controller.dart';
import 'package:nobank_app/features/settings/application/settings_controller.dart';

void main() {
  test('persiste sessão, tema e ocultação do saldo', () async {
    final preferences = MemoryPreferencesStore();
    final session = SessionController(preferences);
    final settings = SettingsController(preferences);

    await session.login();
    settings.toggleTheme();
    settings.setHideBalance(true);
    await Future<void>.delayed(Duration.zero);

    expect(await preferences.readBool('session_authenticated'), isTrue);
    expect(await preferences.readBool('dark_mode'), isTrue);
    expect(await preferences.readBool('hide_balance'), isTrue);
    expect(settings.themeMode, ThemeMode.dark);

    final restoredSession = SessionController(
      preferences,
      initiallyAuthenticated:
          await preferences.readBool('session_authenticated') ?? false,
    );
    final restoredSettings = SettingsController(
      preferences,
      initiallyDark: await preferences.readBool('dark_mode') ?? false,
      initiallyHideBalance: await preferences.readBool('hide_balance') ?? false,
    );
    expect(restoredSession.isAuthenticated, isTrue);
    expect(restoredSettings.themeMode, ThemeMode.dark);
    expect(restoredSettings.hideBalance, isTrue);

    await session.logout();
    expect(await preferences.readBool('session_authenticated'), isFalse);
    session.dispose();
    settings.dispose();
    restoredSession.dispose();
    restoredSettings.dispose();
  });
}

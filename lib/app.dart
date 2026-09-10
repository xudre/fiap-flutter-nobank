import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/routing/app_router.dart';
import 'features/auth/application/session_controller.dart';
import 'features/settings/application/settings_controller.dart';
import 'theme/nobank_theme.dart';

class NoBankApp extends StatefulWidget {
  const NoBankApp({super.key});

  @override
  State<NoBankApp> createState() => _NoBankAppState();
}

class _NoBankAppState extends State<NoBankApp> {
  late final SessionController _session;
  late final SettingsController _settings;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _session = SessionController();
    _settings = SettingsController();
    _router = createRouter(_session);
  }

  @override
  void dispose() {
    _router.dispose();
    _settings.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _session),
        ChangeNotifierProvider.value(value: _settings),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, child) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'NoBank',
          theme: NoBankTheme.light,
          darkTheme: NoBankTheme.dark,
          themeMode: settings.themeMode,
          routerConfig: _router,
        ),
      ),
    );
  }
}

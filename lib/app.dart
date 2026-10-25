import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app_dependencies.dart';
import 'core/routing/app_router.dart';
import 'features/auth/application/session_controller.dart';
import 'features/banking/application/bank_controller.dart';
import 'features/settings/application/settings_controller.dart';
import 'theme/nobank_theme.dart';
import 'features/pix/application/pix_controller.dart';

class NoBankApp extends StatefulWidget {
  const NoBankApp({super.key, this.dependencies});

  final AppDependencies? dependencies;

  @override
  State<NoBankApp> createState() => _NoBankAppState();
}

class _NoBankAppState extends State<NoBankApp> {
  late final AppDependencies _dependencies;
  late final SessionController _session;
  late final SettingsController _settings;
  late final BankController _bank;
  late final GoRouter _router;
  late final PixController _pix;

  @override
  void initState() {
    super.initState();
    _dependencies = widget.dependencies ?? AppDependencies.memory();
    _session = SessionController(
      _dependencies.preferences,
      initiallyAuthenticated: _dependencies.initiallyAuthenticated,
    );
    _settings = SettingsController(
      _dependencies.preferences,
      initiallyDark: _dependencies.initiallyDark,
      initiallyHideBalance: _dependencies.initiallyHideBalance,
    );
    _bank = BankController(_dependencies.bankRepository)..load();
    _pix = PixController(_dependencies.bankRepository);
    _router = createRouter(_session);
  }

  @override
  void dispose() {
    _router.dispose();
    _settings.dispose();
    _bank.dispose();
    _pix.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _session),
        ChangeNotifierProvider.value(value: _settings),
        ChangeNotifierProvider.value(value: _bank),
        ChangeNotifierProvider.value(value: _pix),
        Provider.value(value: _dependencies.bankRepository),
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

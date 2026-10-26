import 'dart:async';
import 'core/observability/app_telemetry.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app_dependencies.dart';
import 'features/cards/application/card_controller.dart';
import 'features/cards/data/card_repository.dart';
import 'core/storage/cache_store.dart';
import 'features/notifications/application/notifications_controller.dart';
import 'features/notifications/data/notification_repository.dart';
import 'features/notifications/domain/app_notification.dart';
import 'features/notifications/presentation/notification_permission_gate.dart';
import 'utils/currency_formatter.dart';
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
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final PixController _pix;
  late final CardController _card;
  late final NotificationsController _notifications;

  @override
  void initState() {
    super.initState();
    _dependencies = widget.dependencies ?? AppDependencies.memory();
    _card = CardController(
      CardRepository(_dependencies.preferences),
      initiallyFrozen: _dependencies.initiallyCardFrozen,
    );
    _session = SessionController(
      _dependencies.preferences,
      initiallyAuthenticated: _dependencies.initiallyAuthenticated,
    )..addListener(_trackSession);
    _settings = SettingsController(
      _dependencies.preferences,
      initiallyDark: _dependencies.initiallyDark,
      initiallyHideBalance: _dependencies.initiallyHideBalance,
    );
    _bank = BankController(
      _dependencies.bankRepository,
      onIncoming: (item) async {
        await _notifications.add(
          AppNotification(
            id: item.id,
            kind: NotificationKind.received,
            body: '${formatCurrency(item.amount)} de João Silva',
            createdAt: item.occurredAt,
            transactionId: item.id,
          ),
        );
      },
    )..load();
    _notifications = NotificationsController(
      NotificationRepository(_dependencies.cache ?? MemoryCacheStore()),
      _dependencies.notificationService,
    )..load();
    _pix = PixController(
      _dependencies.bankRepository,
      onResult: (draft, state, receipt) async {
        final event = switch (state) {
          PixSendState.completed => AppEvent.pixCompleted,
          PixSendState.rejected => AppEvent.pixRejected,
          PixSendState.unknown => AppEvent.pixUnknown,
          _ => null,
        };
        if (event != null) await _dependencies.telemetry.event(event);
        if (state != PixSendState.completed && state != PixSendState.rejected) {
          return;
        }
        await _notifications.add(
          AppNotification(
            id: receipt?.transactionId ?? 'rejected_${draft.idempotencyKey}',
            kind: receipt == null
                ? NotificationKind.rejected
                : NotificationKind.sent,
            body: '${formatCurrency(draft.amount)} para ${draft.recipientName}',
            createdAt: receipt?.createdAt ?? DateTime.now(),
            transactionId: receipt?.transactionId,
          ),
        );
      },
    );
    _router = createRouter(_session, navigatorKey: _navigatorKey);
  }

  void _trackSession() {
    unawaited(
      _dependencies.telemetry.event(
        _session.isAuthenticated ? AppEvent.loginSucceeded : AppEvent.logout,
      ),
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _settings.dispose();
    _card.dispose();
    _bank.dispose();
    _pix.dispose();
    _notifications.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _session),
        ChangeNotifierProvider.value(value: _card),
        ChangeNotifierProvider.value(value: _settings),
        ChangeNotifierProvider.value(value: _bank),
        ChangeNotifierProvider.value(value: _pix),
        ChangeNotifierProvider.value(value: _notifications),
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
          builder: (context, child) => NotificationPermissionGate(
            navigatorKey: _navigatorKey,
            service: _dependencies.notificationService,
            preferences: _dependencies.preferences,
            child: child!,
          ),
        ),
      ),
    );
  }
}

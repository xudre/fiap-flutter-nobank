import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../core/storage/preferences_store.dart';
import '../domain/notification_service.dart';

class NotificationPermissionGate extends StatefulWidget {
  const NotificationPermissionGate({
    super.key,
    required this.service,
    required this.preferences,
    required this.child,
    required this.navigatorKey,
  });
  final NotificationService service;
  final PreferencesStore preferences;
  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;
  @override
  State<NotificationPermissionGate> createState() =>
      _NotificationPermissionGateState();
}

class _NotificationPermissionGateState
    extends State<NotificationPermissionGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _offer());
  }

  Future<void> _offer() async {
    if (widget.service.permission != NotificationPermission.undecided) return;
    final seen = await widget.preferences.readBool('notification_prompt_seen');
    if (!mounted || seen == true) return;
    await showDialog<void>(
      context: widget.navigatorKey.currentContext!,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Receber notificações?'),
        content: const Text(
          kIsWeb
              ? 'Ative os avisos do navegador para acompanhar os eventos de Pix.'
              : 'Ative os avisos do dispositivo para acompanhar os eventos de Pix.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Agora não'),
          ),
          FilledButton(
            onPressed: () {
              final permission = widget.service.requestPermission();
              Navigator.pop(dialogContext);
              permission.catchError((_) => NotificationPermission.denied);
            },
            child: const Text('Ativar notificações'),
          ),
        ],
      ),
    );
    await widget.preferences.writeBool('notification_prompt_seen', true);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

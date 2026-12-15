import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/routing/app_router.dart';
import '../../../theme/nobank_tokens.dart';
import '../application/notifications_controller.dart';
import '../../banking/application/bank_controller.dart';
import 'notification_tile.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  int _filter = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<BankController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NotificationsController>();
    final items = _filter == 2
        ? controller.items.where((_) => false).toList()
        : controller.items;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar ao início',
          onPressed: () => context.goNamed(AppRoutes.home),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Notificações', style: TextStyle(fontSize: 17)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => controller.markRead(null),
            child: const Text('Marcar todas', style: TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              Wrap(
                spacing: 20,
                runSpacing: 8,
                children: [
                  for (var index = 0; index < 3; index++)
                    ChoiceChip(
                      label: Text(['Todas', 'Pix', 'Segurança'][index]),
                      selected: _filter == index,
                      onSelected: (_) => setState(() => _filter = index),
                      showCheckmark: false,
                      labelStyle: const TextStyle(fontSize: 12),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: NoBankTokens.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '●  ${controller.unreadCount} notificações não lidas',
                  style: const TextStyle(
                    color: NoBankTokens.primary,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              for (var index = 0; index < items.length; index++) ...[
                if (index == 0 ||
                    !_sameDay(
                      items[index - 1].createdAt,
                      items[index].createdAt,
                    )) ...[
                  Text(
                    _dayLabel(items[index].createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                NotificationTile(
                  item: items[index],
                  onTap: () {
                    controller.markRead(items[index].id);
                    final id = items[index].transactionId;
                    if (id != null) {
                      context.goNamed(
                        AppRoutes.transactionDetail,
                        pathParameters: {'transactionId': id},
                        queryParameters: const {'origem': 'notificacoes'},
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) {
    final x = a.toLocal(), y = b.toLocal();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }

  String _dayLabel(DateTime value) {
    final now = DateTime.now();
    if (_sameDay(value, now)) return 'HOJE';
    if (_sameDay(value, now.subtract(const Duration(days: 1)))) return 'ONTEM';
    final date = value.toLocal();
    return '${date.day}/${date.month}/${date.year}';
  }
}

import 'package:flutter/material.dart';
import '../../../theme/nobank_tokens.dart';
import '../../../utils/date_formatter.dart';
import '../domain/app_notification.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.item, required this.onTap});
  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final rejected = item.kind == NotificationKind.rejected;
    final arrow = item.kind == NotificationKind.received ? '↙' : '↗';
    return Semantics(
      button: true,
      label:
          '${item.title}. ${item.body}. '
          '${item.isRead ? "Lida" : "Não lida"}',
      excludeSemantics: true,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.surfaceContainer),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 112),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: rejected
                          ? const Color(0xFFEF4444)
                          : NoBankTokens.incomeSurface,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      rejected ? '!' : arrow,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: rejected ? Colors.white : NoBankTokens.income,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(item.body, style: const TextStyle(fontSize: 14)),
                        const SizedBox(height: 20),
                        Text(
                          (rejected ? 'Sem débito · ' : '') +
                              formatTransactionDate(
                                item.createdAt,
                              ).split(', ').last,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!item.isRead)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: NoBankTokens.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

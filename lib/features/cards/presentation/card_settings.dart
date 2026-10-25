import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../theme/nobank_tokens.dart';
import '../application/card_controller.dart';

class CardSettings extends StatelessWidget {
  const CardSettings({super.key, required this.onChanged});
  final Future<void> Function(bool) onChanged;
  @override
  Widget build(BuildContext context) {
    final card = context.watch<CardController>();
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                const _Chip('card_freeze'),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bloqueio temporário',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        card.frozen
                            ? 'Compras e saques bloqueados'
                            : 'Congela compras na hora',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  label: 'Bloqueio temporário',
                  toggled: card.frozen,
                  enabled: !card.saving,
                  child: InkWell(
                    key: const Key('card-freeze'),
                    onTap: card.saving ? null : () => onChanged(!card.frozen),
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      width: 52,
                      height: 48,
                      child: Center(
                        child: Container(
                          width: 52,
                          height: 34,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: card.frozen
                                ? NoBankTokens.primary
                                : colors.outline,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          alignment: card.frozen
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.surfaceContainer),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                const _Chip('card_adjustments'),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Limites e ajustes',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Compras online e por aproximação',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.asset);
  final String asset;
  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainer,
      shape: BoxShape.circle,
    ),
    child: Image.asset(
      'assets/icons/$asset.png',
      width: 19,
      height: 23,
      excludeFromSemantics: true,
    ),
  );
}

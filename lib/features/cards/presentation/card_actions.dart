import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../application/card_controller.dart';

class CardActions extends StatelessWidget {
  const CardActions({super.key, required this.onCopied});
  final VoidCallback onCopied;
  @override
  Widget build(BuildContext context) {
    final card = context.watch<CardController>();
    return Row(
      children: [
        Expanded(
          child: _Action(
            label: card.visible ? 'Ocultar dados' : 'Ver dados',
            onTap: card.toggleVisibility,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _Action(
            label: 'Copiar número',
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: card.data.number));
              onCopied();
            },
          ),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: Theme.of(context).colorScheme.outline),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              'assets/icons/card_view.png',
              width: 22,
              height: 26,
              excludeFromSemantics: true,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );
}

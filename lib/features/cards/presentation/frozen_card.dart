import 'package:flutter/material.dart';
import '../../../theme/nobank_tokens.dart';

class FrozenCard extends StatelessWidget {
  const FrozenCard({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: 'Cartão congelado. Compras e saques bloqueados na simulação.',
      child: Container(
        width: 342,
        constraints: const BoxConstraints(minHeight: 258),
        padding: const EdgeInsets.fromLTRB(24, 70, 24, 52),
        decoration: BoxDecoration(
          color: dark
              ? Theme.of(context).colorScheme.surfaceContainer
              : NoBankTokens.incomeSurface,
          borderRadius: BorderRadius.circular(NoBankTokens.virtualCardRadius),
          boxShadow: const [
            BoxShadow(
              color: Color(0x47780051),
              blurRadius: 16,
              offset: Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/icons/card_freeze.png',
                width: 19,
                height: 23,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'Cartão congelado',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Compras e saques bloqueados',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

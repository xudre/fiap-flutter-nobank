import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/cards/application/card_controller.dart';
import '../../features/cards/presentation/frozen_card.dart';

import '../../theme/nobank_tokens.dart';

class VirtualCard extends StatefulWidget {
  const VirtualCard({super.key});

  @override
  State<VirtualCard> createState() => _VirtualCardState();
}

class _VirtualCardState extends State<VirtualCard> {
  bool _showSensitiveData = false;

  void _toggleSensitiveData() {
    setState(() {
      _showSensitiveData = !_showSensitiveData;
    });
  }

  @override
  Widget build(BuildContext context) {
    final frozen = context.select<CardController?, bool>(
      (state) => state?.frozen ?? false,
    );
    if (frozen) return const FrozenCard();
    final cardNumber = _showSensitiveData
        ? '5421 8204 7346 4519'
        : '•••• •••• •••• 4519';

    return Semantics(
      container: true,
      label: _showSensitiveData
          ? 'Cartão virtual final 4519 com dados visíveis'
          : 'Cartão virtual final 4519 com dados ocultos',
      child: Container(
        width: 342,
        constraints: const BoxConstraints(minHeight: 258),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: NoBankTokens.brandGradient,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'NoBank',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 17,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(
                      NoBankTokens.pillRadius,
                    ),
                  ),
                  child: const Text(
                    'Virtual',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 48),
            ExcludeSemantics(
              child: Text(
                cardNumber,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.3,
                ),
              ),
            ),
            const SizedBox(height: 48),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                const _CardDatum(label: 'TITULAR', value: 'MARINA SILVA'),
                const _CardDatum(label: 'VALIDADE', value: '12/28'),
                IconButton(
                  onPressed: _toggleSensitiveData,
                  tooltip: _showSensitiveData
                      ? 'Ocultar dados do cartão'
                      : 'Exibir dados do cartão',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                    foregroundColor: Colors.white,
                    side: BorderSide.none,
                  ),
                  icon: Icon(
                    _showSensitiveData
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardDatum extends StatelessWidget {
  const _CardDatum({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../../theme/nobank_tokens.dart';
import '../domain/virtual_card_data.dart';

class CardFace extends StatelessWidget {
  const CardFace({super.key, required this.visible, this.active = false});
  final bool visible;
  final bool active;

  @override
  Widget build(BuildContext context) {
    const data = VirtualCardData();
    return Semantics(
      label:
          'Cartão virtual final 4519, '
          '${visible ? "dados fictícios revelados" : "dados ocultos"}',
      excludeSemantics: true,
      child: Container(
        width: 342,
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(minHeight: 258),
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
                const Expanded(
                  child: Text(
                    'NoBank',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    visible
                        ? 'Revelado'
                        : active
                        ? 'Ativo'
                        : 'Virtual',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 70),
            Text(
              visible ? 'Número fictício revelado' : data.maskedNumber,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 64),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: _Datum('TITULAR', data.holder)),
                _Datum(
                  visible ? 'VALIDADE · CVV' : 'VALIDADE',
                  visible ? 'Validade e CVV fictícios' : '12/28',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Datum extends StatelessWidget {
  const _Datum(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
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

import 'package:flutter/material.dart';

import '../../utils/currency_formatter.dart';

class BalanceCard extends StatefulWidget {
  const BalanceCard({super.key, required this.balance});

  final double balance;

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  bool _showBalance = true;

  void _toggleBalance() {
    setState(() {
      _showBalance = !_showBalance;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final balanceText = _showBalance
        ? formatCurrency(widget.balance)
        : 'R\$ ••••••';

    return Card(
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Saldo disponível',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: _toggleBalance,
                  tooltip: _showBalance ? 'Ocultar saldo' : 'Exibir saldo',
                  icon: Icon(
                    _showBalance ? Icons.visibility_off : Icons.visibility,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Semantics(
              label: _showBalance
                  ? 'Saldo disponível de ${formatCurrency(widget.balance)}'
                  : 'Saldo disponível oculto',
              liveRegion: true,
              excludeSemantics: true,
              child: Text(
                balanceText,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              label: 'Cartão virtual final 8204',
              excludeSemantics: true,
              child: Text(
                'Cartão virtual  •••• 8204',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

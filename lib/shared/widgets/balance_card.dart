import 'package:flutter/material.dart';

import '../../theme/nobank_tokens.dart';
import '../../utils/currency_formatter.dart';

class BalanceCard extends StatefulWidget {
  const BalanceCard({
    super.key,
    required this.balance,
    required this.onOpenTransactions,
  });

  final double balance;
  final VoidCallback onOpenTransactions;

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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final formattedBalance = formatCurrency(widget.balance);
    final amountParts = formattedBalance.replaceFirst('R\$ ', '').split(',');

    return Container(
      width: 342,
      constraints: const BoxConstraints(minHeight: 147),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(NoBankTokens.cardRadius),
        border: Border.all(color: colorScheme.outline),
        boxShadow: NoBankTokens.cardShadow,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -38,
            top: -46,
            child: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                color: NoBankTokens.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Saldo disponível',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _toggleBalance,
                      tooltip: _showBalance ? 'Ocultar saldo' : 'Exibir saldo',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        side: BorderSide.none,
                      ),
                      icon: Icon(
                        _showBalance
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                Semantics(
                  label: _showBalance
                      ? 'Saldo disponível de $formattedBalance'
                      : 'Saldo disponível oculto',
                  liveRegion: true,
                  excludeSemantics: true,
                  child: _showBalance
                      ? RichText(
                          textScaler: MediaQuery.textScalerOf(context),
                          text: TextSpan(
                            style: TextStyle(color: colorScheme.onSurface),
                            children: [
                              const TextSpan(
                                text: 'R\$ ',
                                style: TextStyle(
                                  fontFamily: 'DM Sans',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(
                                text:
                                    '${amountParts.first},${amountParts.last}',
                                style: const TextStyle(
                                  fontFamily: 'DM Sans',
                                  fontSize: 36,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1.4,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Text(
                          'R\$ ••••••',
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontSize: 32,
                          ),
                        ),
                ),
                const SizedBox(height: 2),
                TextButton(
                  onPressed: widget.onOpenTransactions,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                  ),
                  child: const Text('Ver extrato →'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

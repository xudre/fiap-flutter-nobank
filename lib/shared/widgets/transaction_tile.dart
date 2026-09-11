import 'package:flutter/material.dart';

import '../../models/bank_transaction.dart';
import '../../theme/nobank_tokens.dart';
import '../../utils/currency_formatter.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, this.onTap});

  final BankTransaction transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.kind == TransactionKind.income;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final signedAmount = isIncome ? transaction.amount : -transaction.amount;
    final usesLargeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    final leadingAndDetails = Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: isIncome
                ? (theme.brightness == Brightness.dark
                      ? NoBankTokens.income.withValues(alpha: 0.18)
                      : NoBankTokens.incomeSurface)
                : colorScheme.surfaceContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
            size: 20,
            color: isIncome
                ? NoBankTokens.income
                : colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transaction.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                transaction.category,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final amountAndDate = Semantics(
      label:
          '${isIncome ? 'Entrada' : 'Saída'} de ${formatCurrency(transaction.amount)} em ${transaction.dateLabel}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            formatCurrency(signedAmount),
            style: theme.textTheme.titleMedium?.copyWith(
              color: isIncome ? NoBankTokens.income : colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            transaction.dateLabel,
            textAlign: TextAlign.end,
            style: theme.textTheme.labelSmall?.copyWith(
              color: NoBankTokens.grayChateau,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    final content = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(NoBankTokens.cardRadius),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: NoBankTokens.cardShadow,
      ),
      child: usesLargeText
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                leadingAndDetails,
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerRight, child: amountAndDate),
              ],
            )
          : Row(
              children: [
                Expanded(child: leadingAndDetails),
                const SizedBox(width: 12),
                amountAndDate,
              ],
            ),
    );
    if (onTap == null) return content;
    return Semantics(
      button: true,
      label: 'Abrir detalhes de ${transaction.title}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NoBankTokens.cardRadius),
        child: content,
      ),
    );
  }
}

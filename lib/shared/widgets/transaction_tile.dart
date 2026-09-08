import 'package:flutter/material.dart';

import '../../models/bank_transaction.dart';
import '../../utils/currency_formatter.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction});

  final BankTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.kind == TransactionKind.income;
    final colorScheme = Theme.of(context).colorScheme;
    final amountColor = isIncome ? colorScheme.primary : colorScheme.onSurface;
    final signedAmount = isIncome ? transaction.amount : -transaction.amount;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: isIncome
            ? colorScheme.primaryContainer
            : colorScheme.secondaryContainer,
        foregroundColor: isIncome
            ? colorScheme.onPrimaryContainer
            : colorScheme.onSecondaryContainer,
        child: Icon(isIncome ? Icons.south_west : Icons.north_east),
      ),
      title: Text(transaction.title),
      subtitle: Text('${transaction.category} • ${transaction.dateLabel}'),
      trailing: Semantics(
        label:
            '${isIncome ? 'Entrada' : 'Saída'} de ${formatCurrency(transaction.amount)}',
        excludeSemantics: true,
        child: Text(
          formatCurrency(signedAmount),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: amountColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

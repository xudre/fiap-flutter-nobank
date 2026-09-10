import 'package:flutter/material.dart';

import '../../../models/bank_transaction.dart';
import '../../../shared/widgets/transaction_tile.dart';
import '../../../theme/nobank_tokens.dart';

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Extrato',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Movimentações recentes da conta.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Scrollbar(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 128),
                  itemCount: sampleTransactions.length,
                  itemBuilder: (context, index) => ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: NoBankTokens.maxContentWidth,
                    ),
                    child: TransactionTile(
                      transaction: sampleTransactions[index],
                    ),
                  ),
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

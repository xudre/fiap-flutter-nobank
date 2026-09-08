import 'package:flutter/material.dart';

import '../../../models/bank_transaction.dart';
import '../../../shared/widgets/balance_card.dart';
import '../../../shared/widgets/quick_actions.dart';
import '../../../shared/widgets/transaction_tile.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpenTransactions});

  final VoidCallback onOpenTransactions;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Boa tarde, Marina',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Acompanhe sua conta e acesse os serviços mais usados.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 760) {
                    return const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BalanceCard(balance: 6532.17),
                        SizedBox(height: 24),
                        _SectionTitle('Acesso rápido'),
                        SizedBox(height: 12),
                        QuickActions(),
                      ],
                    );
                  }

                  return const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: BalanceCard(balance: 6532.17)),
                      SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SectionTitle('Acesso rápido'),
                            SizedBox(height: 12),
                            QuickActions(),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  const Expanded(child: _SectionTitle('Últimas movimentações')),
                  TextButton(
                    onPressed: onOpenTransactions,
                    child: const Text('Ver extrato'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 3,
                  itemBuilder: (context, index) =>
                      TransactionTile(transaction: sampleTransactions[index]),
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

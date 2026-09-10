import 'package:flutter/material.dart';

import '../../../models/bank_transaction.dart';
import '../../../shared/widgets/balance_card.dart';
import '../../../shared/widgets/quick_actions.dart';
import '../../../shared/widgets/transaction_tile.dart';
import '../../../shared/widgets/virtual_card.dart';
import '../../../theme/nobank_tokens.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onOpenTransactions,
    required this.onOpenPix,
    required this.showBalance,
    required this.onToggleBalance,
  });

  final VoidCallback onOpenTransactions;
  final VoidCallback onOpenPix;
  final bool showBalance;
  final VoidCallback onToggleBalance;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 128),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: NoBankTokens.maxContentWidth,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide =
                  constraints.maxWidth >= NoBankTokens.wideLayoutBreakpoint;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Boa tarde, Marina',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Acompanhe sua conta e acesse os serviços mais usados.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (isWide)
                    _WideOverview(
                      onOpenTransactions: onOpenTransactions,
                      onOpenPix: onOpenPix,
                      showBalance: showBalance,
                      onToggleBalance: onToggleBalance,
                    )
                  else
                    _NarrowOverview(
                      onOpenTransactions: onOpenTransactions,
                      onOpenPix: onOpenPix,
                      showBalance: showBalance,
                      onToggleBalance: onToggleBalance,
                    ),
                  const SizedBox(height: 36),
                  _SectionHeader(
                    title: 'Últimas movimentações',
                    actionLabel: 'Ver todas',
                    onAction: onOpenTransactions,
                  ),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 3,
                      itemBuilder: (context, index) => TransactionTile(
                        transaction: sampleTransactions[index],
                      ),
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NarrowOverview extends StatelessWidget {
  const _NarrowOverview({
    required this.onOpenTransactions,
    required this.onOpenPix,
    required this.showBalance,
    required this.onToggleBalance,
  });

  final VoidCallback onOpenTransactions;
  final VoidCallback onOpenPix;
  final bool showBalance;
  final VoidCallback onToggleBalance;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BalanceCard(
          balance: 6532.17,
          onOpenTransactions: onOpenTransactions,
          showBalance: showBalance,
          onToggleBalance: onToggleBalance,
        ),
        const SizedBox(height: 28),
        const _SectionHeader(title: 'Acesso rápido'),
        const SizedBox(height: 14),
        QuickActions(onPixPressed: onOpenPix),
        const SizedBox(height: 34),
        const _SectionHeader(title: 'Meu cartão'),
        const SizedBox(height: 14),
        const VirtualCard(),
      ],
    );
  }
}

class _WideOverview extends StatelessWidget {
  const _WideOverview({
    required this.onOpenTransactions,
    required this.onOpenPix,
    required this.showBalance,
    required this.onToggleBalance,
  });

  final VoidCallback onOpenTransactions;
  final VoidCallback onOpenPix;
  final bool showBalance;
  final VoidCallback onToggleBalance;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 32,
      runSpacing: 32,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        SizedBox(
          width: 342,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BalanceCard(
                balance: 6532.17,
                onOpenTransactions: onOpenTransactions,
                showBalance: showBalance,
                onToggleBalance: onToggleBalance,
              ),
              const SizedBox(height: 28),
              const _SectionHeader(title: 'Acesso rápido'),
              const SizedBox(height: 14),
              QuickActions(onPixPressed: onOpenPix),
            ],
          ),
        ),
        const SizedBox(
          width: 342,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(title: 'Meu cartão'),
              SizedBox(height: 14),
              VirtualCard(),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({this.title, this.actionLabel, this.onAction});

  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            title ?? '',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        if (actionLabel != null) ...[
          const SizedBox(width: 16),
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/balance_card.dart';
import '../../../shared/widgets/data_status_banner.dart';
import '../../../shared/widgets/quick_actions.dart';
import '../../../shared/widgets/transaction_tile.dart';
import '../../../shared/widgets/virtual_card.dart';
import '../../../theme/nobank_tokens.dart';
import '../../banking/application/bank_controller.dart';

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
    final bank = context.watch<BankController>();
    if (bank.state == BankLoadState.loading) {
      return const _HomeLoading();
    }
    if (bank.state == BankLoadState.error || bank.account == null) {
      return DataErrorState(
        message:
            bank.errorMessage ?? 'Verifique a API local e tente novamente.',
        onRetry: bank.load,
      );
    }
    final transactions = bank.transactions.take(3).toList();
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
                  if (bank.isStale) ...[
                    DataStatusBanner(
                      message: 'Sem conexão. Exibindo os últimos dados salvos.',
                      onRetry: bank.load,
                    ),
                    const SizedBox(height: 20),
                  ],
                  Text(
                    'Boa tarde, ${bank.account!.holderName}',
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
                      balance: bank.account!.balance,
                    )
                  else
                    _NarrowOverview(
                      onOpenTransactions: onOpenTransactions,
                      onOpenPix: onOpenPix,
                      showBalance: showBalance,
                      onToggleBalance: onToggleBalance,
                      balance: bank.account!.balance,
                    ),
                  const SizedBox(height: 36),
                  _SectionHeader(
                    title: 'Últimas movimentações',
                    actionLabel: 'Ver todas',
                    onAction: onOpenTransactions,
                  ),
                  const SizedBox(height: 14),
                  if (transactions.isEmpty)
                    Text(
                      'Ainda não há movimentações para exibir.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: transactions.length,
                        itemBuilder: (context, index) =>
                            TransactionTile(transaction: transactions[index]),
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
    required this.balance,
  });

  final VoidCallback onOpenTransactions;
  final VoidCallback onOpenPix;
  final bool showBalance;
  final VoidCallback onToggleBalance;
  final double balance;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BalanceCard(
          balance: balance,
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
    required this.balance,
  });

  final VoidCallback onOpenTransactions;
  final VoidCallback onOpenPix;
  final bool showBalance;
  final VoidCallback onToggleBalance;
  final double balance;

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
                balance: balance,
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

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: 'Carregando dados da conta',
        child: const CircularProgressIndicator(),
      ),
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

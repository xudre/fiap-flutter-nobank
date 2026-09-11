import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../models/bank_transaction.dart';
import '../../../shared/widgets/data_status_banner.dart';
import '../../../shared/widgets/transaction_tile.dart';
import '../../../theme/nobank_tokens.dart';
import '../../banking/application/bank_controller.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final _searchController = TextEditingController();
  int _selectedPeriod = 0;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_refreshSearch);
  }

  @override
  void dispose() {
    _searchController.removeListener(_refreshSearch);
    _searchController.dispose();
    super.dispose();
  }

  void _refreshSearch() => setState(() {});

  List<BankTransaction> _filteredTransactions(List<BankTransaction> source) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return source;
    return source.where((transaction) {
      return transaction.title.toLowerCase().contains(query) ||
          transaction.category.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watch<BankController>();
    final transactions = _filteredTransactions(bank.transactions);
    final colors = Theme.of(context).colorScheme;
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
                  const SizedBox(height: 16),
                  if (bank.isStale) ...[
                    DataStatusBanner(
                      message: 'Sem conexão. Exibindo o extrato salvo.',
                      onRetry: bank.load,
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextField(
                    key: const Key('transaction-search'),
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar transação...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          NoBankTokens.pillRadius,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          NoBankTokens.pillRadius,
                        ),
                        borderSide: BorderSide(color: colors.outline),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var index = 0; index < 3; index++)
                        ChoiceChip(
                          label: Text(['7 dias', '15 dias', '30 dias'][index]),
                          selected: _selectedPeriod == index,
                          onSelected: (_) =>
                              setState(() => _selectedPeriod = index),
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.tune_rounded, size: 18),
                        label: const Text('Filtros'),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: bank.state == BankLoadState.loading
                  ? const _TransactionSkeleton()
                  : bank.state == BankLoadState.error
                  ? DataErrorState(
                      message:
                          bank.errorMessage ??
                          'Verifique a API local e tente novamente.',
                      onRetry: bank.load,
                    )
                  : transactions.isEmpty
                  ? const _EmptyTransactions()
                  : Scrollbar(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(24, 6, 24, 128),
                        itemCount: transactions.length,
                        itemBuilder: (context, index) => ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: NoBankTokens.maxContentWidth,
                          ),
                          child: TransactionTile(
                            transaction: transactions[index],
                            onTap: () => context.goNamed(
                              AppRoutes.transactionDetail,
                              pathParameters: {
                                'transactionId': transactions[index].id,
                              },
                            ),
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

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 128),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: NoBankTokens.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.compare_arrows_rounded,
                color: NoBankTokens.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Nenhuma transação encontrada',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Ajuste o período ou os filtros para tentar outra busca.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionSkeleton extends StatelessWidget {
  const _TransactionSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 128),
      itemCount: 4,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) => Container(
        height: 78,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFECFDF5)),
        ),
        child: Row(
          children: [
            const _SkeletonBlock(width: 46, height: 46, circular: true),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _SkeletonBlock(width: 132, height: 12),
                  SizedBox(height: 8),
                  _SkeletonBlock(width: 96, height: 10),
                ],
              ),
            ),
            const _SkeletonBlock(width: 72, height: 12),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.width,
    required this.height,
    this.circular = false,
  });

  final double width;
  final double height;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(circular ? width / 2 : 999),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../models/bank_transaction.dart';
import '../../../shared/widgets/nobank_page_frame.dart';
import '../../../theme/nobank_tokens.dart';
import '../../../utils/currency_formatter.dart';
import '../../banking/data/bank_repository.dart';

class TransactionDetailPage extends StatefulWidget {
  const TransactionDetailPage({super.key, required this.transactionId});

  final String transactionId;

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  Future<BankTransaction>? _transaction;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _transaction ??= context.read<BankRepository>().getTransaction(
      widget.transactionId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NoBankPageFrame(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 76,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.goNamed(AppRoutes.transactions),
                      tooltip: 'Voltar',
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(
                      child: Text(
                        'Detalhe da transação',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: FutureBuilder<BankTransaction>(
                  future: _transaction,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return Center(
                        child: FilledButton(
                          onPressed: () => setState(() {
                            _transaction = context
                                .read<BankRepository>()
                                .getTransaction(widget.transactionId);
                          }),
                          child: const Text('Tentar novamente'),
                        ),
                      );
                    }
                    final transaction = snapshot.data!;
                    final isIncome = transaction.kind == TransactionKind.income;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: NoBankTokens.primary.withValues(
                                alpha: 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isIncome
                                  ? Icons.south_west_rounded
                                  : Icons.north_east_rounded,
                              color: NoBankTokens.primary,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            transaction.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            formatCurrency(
                              isIncome
                                  ? transaction.amount
                                  : -transaction.amount,
                            ),
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                          const SizedBox(height: 24),
                          _DetailRow(
                            label: 'Categoria',
                            value: transaction.category,
                          ),
                          _DetailRow(
                            label: 'Data',
                            value: transaction.dateLabel,
                          ),
                          _DetailRow(label: 'ID', value: transaction.id),
                          if (transaction.receiptId != null) ...[
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: () => context.goNamed(
                                  AppRoutes.pixReceipt,
                                  pathParameters: {
                                    'transactionId': transaction.receiptId!,
                                  },
                                ),
                                child: const Text('Ver comprovante'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

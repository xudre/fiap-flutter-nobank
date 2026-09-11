import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../shared/widgets/nobank_page_frame.dart';
import '../../../theme/nobank_tokens.dart';
import '../../../utils/currency_formatter.dart';
import '../../banking/data/bank_repository.dart';
import '../domain/pix_receipt.dart';

class PixReceiptPage extends StatefulWidget {
  const PixReceiptPage({super.key, required this.transactionId});

  final String transactionId;

  @override
  State<PixReceiptPage> createState() => _PixReceiptPageState();
}

class _PixReceiptPageState extends State<PixReceiptPage> {
  Future<PixReceipt>? _receipt;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _receipt ??= context.read<BankRepository>().getReceipt(
      widget.transactionId,
    );
  }

  void _retry() {
    setState(() {
      _receipt = context.read<BankRepository>().getReceipt(
        widget.transactionId,
      );
    });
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () =>
                            context.goNamed(AppRoutes.transactions),
                        tooltip: 'Voltar',
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      Expanded(
                        child: Text(
                          'Comprovante Pix',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: FutureBuilder<PixReceipt>(
                  future: _receipt,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData) {
                      return Center(
                        child: FilledButton(
                          onPressed: _retry,
                          child: const Text('Tentar novamente'),
                        ),
                      );
                    }
                    return _ReceiptContent(receipt: snapshot.data!);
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

class _ReceiptContent extends StatelessWidget {
  const _ReceiptContent({required this.receipt});

  final PixReceipt receipt;

  void _copyId(BuildContext context) {
    Clipboard.setData(ClipboardData(text: receipt.transactionId));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('ID da transação copiado.')));
  }

  String get _dateLabel {
    final local = receipt.createdAt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'NoBank',
                        style: TextStyle(
                          color: NoBankTokens.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(
                          NoBankTokens.pillRadius,
                        ),
                      ),
                      child: const Text(
                        'CONCLUÍDO',
                        style: TextStyle(
                          color: Color(0xFF059669),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Pix enviado',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    formatCurrency(receipt.amount),
                    style: Theme.of(
                      context,
                    ).textTheme.displaySmall?.copyWith(fontSize: 34),
                  ),
                ),
                const Divider(height: 24),
                _ReceiptData(
                  label: 'DESTINO',
                  value:
                      '${receipt.recipientName}\n${receipt.institution} · ${receipt.account}',
                ),
                _ReceiptData(
                  label: 'ORIGEM',
                  value: '${receipt.originName}\n${receipt.originAccount}',
                ),
                _ReceiptData(label: 'DATA E HORA', value: _dateLabel),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: NoBankTokens.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ID DA TRANSAÇÃO',
                              style: TextStyle(
                                color: NoBankTokens.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              receipt.transactionId,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _copyId(context),
                        tooltip: 'Copiar ID',
                        icon: const Icon(
                          Icons.copy_rounded,
                          color: NoBankTokens.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Compartilhamento simulado no navegador.'),
                ),
              ),
              child: const Text('Compartilhar comprovante'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.goNamed(AppRoutes.home),
            child: const Text('Voltar ao início'),
          ),
        ],
      ),
    );
  }
}

class _ReceiptData extends StatelessWidget {
  const _ReceiptData({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: NoBankTokens.primary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

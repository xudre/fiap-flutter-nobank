import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../shared/widgets/data_status_banner.dart';
import '../../../shared/widgets/nobank_page_frame.dart';
import '../../../utils/currency_formatter.dart';
import '../../banking/data/bank_repository.dart';
import '../domain/pix_draft.dart';
import '../domain/pix_receipt.dart';

class PixResultPage extends StatefulWidget {
  const PixResultPage.success({super.key, required this.transactionId})
    : draft = null,
      success = true;

  const PixResultPage.failure({super.key, required PixDraft this.draft})
    : transactionId = null,
      success = false;

  final String? transactionId;
  final PixDraft? draft;
  final bool success;

  @override
  State<PixResultPage> createState() => _PixResultPageState();
}

class _PixResultPageState extends State<PixResultPage> {
  Future<PixReceipt>? _receipt;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.success) _receipt ??= _load();
  }

  @override
  void didUpdateWidget(covariant PixResultPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.transactionId != oldWidget.transactionId && widget.success) {
      _receipt = _load();
    }
  }

  Future<PixReceipt> _load() =>
      context.read<BankRepository>().getReceipt(widget.transactionId!);

  void _retry() => setState(() => _receipt = _load());

  Widget _queryState(Widget child) => Scaffold(
    body: NoBankPageFrame(child: SafeArea(child: child)),
  );

  @override
  Widget build(BuildContext context) {
    if (!widget.success) return _FailureResult(draft: widget.draft!);
    return FutureBuilder<PixReceipt>(
      future: _receipt,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _queryState(const Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return _queryState(
            DataErrorState(
              message: 'Não foi possível consultar o resultado da transação.',
              onRetry: _retry,
            ),
          );
        }
        final receipt = snapshot.data!;
        return _ResultScaffold(
          success: true,
          amount: receipt.amount,
          recipient: receipt.recipientName,
          onPrimary: () => context.goNamed(
            AppRoutes.pixReceipt,
            pathParameters: {'transactionId': widget.transactionId!},
          ),
        );
      },
    );
  }
}

class _FailureResult extends StatelessWidget {
  const _FailureResult({required this.draft});

  final PixDraft draft;

  @override
  Widget build(BuildContext context) {
    return _ResultScaffold(
      success: false,
      amount: draft.amount,
      recipient: draft.recipientName,
      onPrimary: () => context.goNamed(AppRoutes.pix, extra: draft),
    );
  }
}

class _ResultScaffold extends StatelessWidget {
  const _ResultScaffold({
    required this.success,
    required this.amount,
    required this.recipient,
    required this.onPrimary,
  });

  final bool success;
  final double? amount;
  final String? recipient;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    final statusColor = success
        ? const Color(0xFF059669)
        : const Color(0xFFEF4444);
    final statusSurface = success
        ? const Color(0xFFECFDF5)
        : const Color(0xFFFEF2F2);
    return Scaffold(
      body: NoBankPageFrame(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 44, 24, 28),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 112,
                  height: 112,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: statusSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      success ? Icons.check_rounded : Icons.close_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  success ? 'Pix enviado!' : 'Pix não enviado',
                  style: Theme.of(
                    context,
                  ).textTheme.headlineLarge?.copyWith(fontSize: 28),
                ),
                const SizedBox(height: 10),
                Text(
                  success
                      ? 'A transferência foi concluída com sucesso.'
                      : 'Não foi possível concluir a transferência. Verifique sua conexão e tente novamente.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: amount == null
                      ? const Center(child: CircularProgressIndicator())
                      : Column(
                          children: [
                            Text(
                              formatCurrency(amount!),
                              style: Theme.of(
                                context,
                              ).textTheme.headlineLarge?.copyWith(fontSize: 30),
                            ),
                            Text(
                              'para $recipient',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: statusSurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    success
                        ? 'O valor já foi debitado do seu saldo.'
                        : 'Nenhum valor foi debitado da sua conta.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onPrimary,
                    child: Text(
                      success ? 'Ver comprovante' : 'Tentar novamente',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.goNamed(AppRoutes.home),
                  child: const Text('Voltar ao início'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

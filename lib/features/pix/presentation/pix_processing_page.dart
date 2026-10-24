import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../shared/widgets/nobank_page_frame.dart';
import '../../../theme/nobank_tokens.dart';
import '../../../utils/currency_formatter.dart';
import '../../banking/application/bank_controller.dart';
import '../../banking/data/bank_repository.dart';
import '../domain/pix_draft.dart';

class PixProcessingPage extends StatefulWidget {
  const PixProcessingPage({super.key, required this.draft});

  final PixDraft draft;

  @override
  State<PixProcessingPage> createState() => _PixProcessingPageState();
}

class _PixProcessingPageState extends State<PixProcessingPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _send());
  }

  Future<void> _send() async {
    try {
      final receipt = await context.read<BankRepository>().sendPix(
        widget.draft,
      );
      if (!mounted) return;
      await context.read<BankController>().load();
      if (!mounted) return;
      context.goNamed(
        AppRoutes.pixSuccess,
        pathParameters: {'transactionId': receipt.transactionId},
      );
    } on PixOutcomeUnknown {
      // Mantém a composição de processamento, sem declarar uma rejeição.
      // A interface de resultado incerto fica fora desta implementação.
    } catch (_) {
      if (!mounted) return;
      context.goNamed(AppRoutes.pixFailure, extra: widget.draft);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NoBankPageFrame(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 54, 24, 42),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 112,
                  height: 112,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: NoBankTokens.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(
                    dimension: 64,
                    child: CircularProgressIndicator(
                      strokeWidth: 7,
                      color: NoBankTokens.primary,
                      backgroundColor: Color(0xFFF3F4F6),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Enviando seu Pix',
                  style: Theme.of(
                    context,
                  ).textTheme.headlineLarge?.copyWith(fontSize: 28),
                ),
                const SizedBox(height: 10),
                Text(
                  'Estamos confirmando a transferência. Isso costuma levar apenas alguns segundos.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                _TransferSummary(draft: widget.draft),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: NoBankTokens.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Mantenha o aplicativo aberto até a confirmação.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: NoBankTokens.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Processando transferência...',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                const LinearProgressIndicator(
                  minHeight: 6,
                  value: 0.67,
                  color: NoBankTokens.primary,
                  borderRadius: BorderRadius.all(Radius.circular(3)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TransferSummary extends StatelessWidget {
  const _TransferSummary({required this.draft});

  final PixDraft draft;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            formatCurrency(draft.amount),
            style: Theme.of(
              context,
            ).textTheme.headlineLarge?.copyWith(fontSize: 30),
          ),
          const SizedBox(height: 4),
          Text(
            'para ${draft.recipientName} · ${draft.institution}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

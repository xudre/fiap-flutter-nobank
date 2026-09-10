import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_router.dart';
import '../../../shared/widgets/nobank_page_frame.dart';
import '../../../utils/currency_formatter.dart';
import '../domain/pix_draft.dart';

class PixResultPage extends StatelessWidget {
  const PixResultPage.success({super.key, required this.draft})
    : success = true;

  const PixResultPage.failure({super.key, required this.draft})
    : success = false;

  final PixDraft draft;
  final bool success;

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
                  child: Column(
                    children: [
                      Text(
                        formatCurrency(draft.amount),
                        style: Theme.of(
                          context,
                        ).textTheme.headlineLarge?.copyWith(fontSize: 30),
                      ),
                      Text(
                        'para ${draft.recipientName} · ${draft.institution}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 15,
                  ),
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
                    onPressed: () => success
                        ? context.goNamed(AppRoutes.pixReceipt, extra: draft)
                        : context.goNamed(AppRoutes.pix, extra: draft),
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

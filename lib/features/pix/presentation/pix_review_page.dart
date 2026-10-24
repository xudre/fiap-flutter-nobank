import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_router.dart';
import '../../../shared/widgets/nobank_page_frame.dart';
import '../../../theme/nobank_tokens.dart';
import '../../../utils/currency_formatter.dart';
import '../domain/pix_draft.dart';

class PixReviewPage extends StatefulWidget {
  const PixReviewPage({super.key, required this.draft});

  final PixDraft draft;

  @override
  State<PixReviewPage> createState() => _PixReviewPageState();
}

class _PixReviewPageState extends State<PixReviewPage> {
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _messageController.text = widget.draft.message ?? '';
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _confirm() {
    final text = _messageController.text.trim();
    final message = text.isEmpty ? null : text;
    final draft = PixDraft(
      amount: widget.draft.amount,
      key: widget.draft.key,
      recipientName: widget.draft.recipientName,
      institution: widget.draft.institution,
      account: widget.draft.account,
      message: message,
      idempotencyKey: message == widget.draft.message
          ? widget.draft.idempotencyKey
          : null,
    ).identified();
    context.goNamed(AppRoutes.pixProcessing, extra: draft);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: NoBankPageFrame(
        child: SafeArea(
          child: Column(
            children: [
              _ReviewAppBar(
                onBack: () =>
                    context.goNamed(AppRoutes.pix, extra: widget.draft),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                  child: Column(
                    children: [
                      Text(
                        'Confirme os dados antes de transferir.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: colors.outline),
                          boxShadow: NoBankTokens.cardShadow,
                        ),
                        child: Column(
                          children: [
                            Text(
                              'VALOR A TRANSFERIR',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    letterSpacing: 1.8,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              formatCurrency(widget.draft.amount),
                              style: Theme.of(
                                context,
                              ).textTheme.displaySmall?.copyWith(fontSize: 36),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: colors.outline),
                        ),
                        child: Column(
                          children: [
                            _DataRow(
                              label: 'Para',
                              value: widget.draft.recipientName,
                              leading: const CircleAvatar(
                                radius: 14,
                                backgroundColor: Color(0xFFF9E8F3),
                                child: Text(
                                  'JS',
                                  style: TextStyle(
                                    color: NoBankTokens.primary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            _DataRow(
                              label: 'Instituição',
                              value: widget.draft.institution,
                            ),
                            _DataRow(
                              label: 'Conta',
                              value: widget.draft.account,
                            ),
                            const _DataRow(
                              label: 'Data',
                              value: 'Hoje',
                              trailing: _ImmediateBadge(),
                              isLast: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _messageController,
                        maxLength: 80,
                        decoration: const InputDecoration(
                          labelText: 'Mensagem',
                          hintText: 'Adicionar mensagem (opcional)',
                          suffixIcon: Icon(Icons.edit_outlined),
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('pix-confirm'),
                          onPressed: _confirm,
                          child: const Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Confirmar Transferência',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 19),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewAppBar extends StatelessWidget {
  const _ReviewAppBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            IconButton(
              onPressed: onBack,
              tooltip: 'Voltar',
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            Expanded(
              child: Text(
                'Revisão de Pix',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.label,
    required this.value,
    this.leading,
    this.trailing,
    this.isLast = false,
  });

  final String label;
  final String value;
  final Widget? leading;
  final Widget? trailing;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Spacer(),
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

class _ImmediateBadge extends StatelessWidget {
  const _ImmediateBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(NoBankTokens.pillRadius),
      ),
      child: const Text(
        'Imediato',
        style: TextStyle(
          color: Color(0xFF059669),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

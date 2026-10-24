import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../shared/widgets/nobank_page_frame.dart';
import '../../../theme/nobank_tokens.dart';
import '../../../utils/currency_formatter.dart';
import '../../../utils/input_formatters.dart';
import '../../../utils/validators.dart';
import '../../banking/application/bank_controller.dart';
import '../domain/pix_draft.dart';

class PixPage extends StatefulWidget {
  const PixPage({super.key, this.initialDraft});

  final PixDraft? initialDraft;

  @override
  State<PixPage> createState() => _PixPageState();
}

class _PixPageState extends State<PixPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController(text: '0,00');
  final _keyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    if (draft == null) return;
    _amountController.text = draft.amount
        .toStringAsFixed(2)
        .replaceAll('.', ',');
    _keyController.text = draft.key;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    final entered = PixDraft(
      amount: parseCurrency(_amountController.text),
      key: _keyController.text.trim(),
    );
    final previous = widget.initialDraft;
    final unchanged =
        previous != null &&
        previous.amountCents == entered.amountCents &&
        previous.key == entered.key;
    final draft = (unchanged ? previous : entered).identified();
    context.goNamed(AppRoutes.pixReview, extra: draft);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final account = context.watch<BankController>().account;
    final availableBalance = account?.balance ?? 0;
    return Scaffold(
      body: NoBankPageFrame(
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _PixAppBar(
                  title: 'Enviar Pix',
                  onBack: () => context.goNamed(AppRoutes.home),
                  action: IconButton(
                    onPressed: () {},
                    tooltip: 'Ler QR Code',
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 46, 24, 24),
                    child: Column(
                      children: [
                        Text(
                          'Qual o valor?',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('pix-amount'),
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            CurrencyInputFormatter(),
                          ],
                          style: Theme.of(context).textTheme.displaySmall
                              ?.copyWith(
                                fontSize: 52,
                                color: colors.onSurface,
                                letterSpacing: -2,
                              ),
                          decoration: const InputDecoration(
                            prefixText: 'R\$ ',
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                          ),
                          validator: (value) {
                            final amount = parseCurrency(value ?? '');
                            if (amount <= 0) {
                              return 'Informe um valor maior que zero.';
                            }
                            if (amount > availableBalance) {
                              return 'O valor supera o saldo disponível.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: NoBankTokens.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(
                              NoBankTokens.pillRadius,
                            ),
                          ),
                          child: Text(
                            '▣  Saldo disponível · ${formatCurrency(availableBalance)}',
                            style: const TextStyle(
                              color: NoBankTokens.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 34),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: colors.outline),
                            boxShadow: NoBankTokens.cardShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Para quem você quer transferir?',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                key: const Key('pix-key'),
                                controller: _keyController,
                                validator: Validators.pixKey,
                                decoration: InputDecoration(
                                  hintText: 'CPF, CNPJ, e-mail ou chave',
                                  border: const OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(NoBankTokens.pillRadius),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      NoBankTokens.pillRadius,
                                    ),
                                    borderSide: BorderSide(
                                      color: colors.outline,
                                    ),
                                  ),
                                  suffixIcon: const Icon(
                                    Icons.content_paste_rounded,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _KeyTypeChip(label: 'CPF', selected: true),
                                  _KeyTypeChip(label: 'E-mail'),
                                  _KeyTypeChip(label: 'Celular'),
                                  _KeyTypeChip(label: 'Aleatória'),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'RECENTES',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  letterSpacing: 1.8,
                                ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          children: [
                            _RecentRecipient(initials: 'JS', name: 'João S.'),
                            SizedBox(width: 18),
                            _RecentRecipient(initials: 'MN', name: 'Netflix'),
                            SizedBox(width: 18),
                            _RecentRecipient(initials: 'AL', name: 'Ana L.'),
                          ],
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            key: const Key('pix-continue'),
                            onPressed: _continue,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Continuar'),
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
      ),
    );
  }
}

class _PixAppBar extends StatelessWidget {
  const _PixAppBar({required this.title, required this.onBack, this.action});

  final String title;
  final VoidCallback onBack;
  final Widget? action;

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
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            SizedBox(width: 40, height: 40, child: action),
          ],
        ),
      ),
    );
  }
}

class _KeyTypeChip extends StatelessWidget {
  const _KeyTypeChip({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: selected
            ? NoBankTokens.primary.withValues(alpha: 0.1)
            : Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(NoBankTokens.pillRadius),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: selected
              ? NoBankTokens.primary
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _RecentRecipient extends StatelessWidget {
  const _RecentRecipient({required this.initials, required this.name});

  final String initials;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.surface,
            border: Border.all(color: Theme.of(context).colorScheme.outline),
          ),
          child: Text(
            initials,
            style: const TextStyle(
              color: NoBankTokens.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(name, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/routing/app_router.dart';
import '../../../theme/nobank_tokens.dart';
import '../application/card_controller.dart';
import 'card_face.dart';
import 'frozen_card.dart';
import 'card_actions.dart';
import 'card_settings.dart';

class CardsPage extends StatefulWidget {
  const CardsPage({super.key});
  @override
  State<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends State<CardsPage> {
  String? _feedback;
  bool _active = false;

  Future<void> _freeze(bool value) async {
    final controller = context.read<CardController>();
    final saved = await controller.setFrozen(value);
    if (!mounted) return;
    setState(() {
      _active = !value && saved;
      _feedback = saved
          ? (value ? null : 'Cartão descongelado')
          : controller.errorMessage;
    });
  }

  @override
  Widget build(BuildContext context) {
    final card = context.watch<CardController>();
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 128),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 342),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Cartão virtual',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.goNamed(AppRoutes.home),
                    tooltip: 'Voltar ao início',
                    icon: Image.asset(
                      'assets/icons/back.png',
                      width: 20,
                      height: 24,
                      excludeFromSemantics: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (card.frozen)
                const FrozenCard()
              else
                CardFace(visible: card.visible, active: _active),
              const SizedBox(height: 20),
              CardActions(
                onCopied: () {
                  if (mounted) setState(() => _feedback = 'Número copiado');
                },
              ),
              const SizedBox(height: 20),
              CardSettings(onChanged: _freeze),
              if (_feedback != null) ...[
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: card.errorMessage == null
                          ? NoBankTokens.income
                          : colors.error,
                    ),
                  ),
                  child: Text(
                    _feedback!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

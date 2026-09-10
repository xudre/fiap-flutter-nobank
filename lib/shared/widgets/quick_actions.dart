import 'package:flutter/material.dart';

import '../../theme/nobank_tokens.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key, required this.onPixPressed});

  final VoidCallback onPixPressed;

  static const _actions = <({IconData icon, String label})>[
    (icon: Icons.pix, label: 'Pix'),
    (icon: Icons.receipt_long_outlined, label: 'Pagar'),
    (icon: Icons.swap_horiz_rounded, label: 'Transferir'),
    (icon: Icons.credit_card_outlined, label: 'Cartões'),
  ];

  void _showMessage(BuildContext context, String action) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$action está disponível para demonstração da interface.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 342),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const spacing = 6.0;
          final itemWidth = (constraints.maxWidth - spacing * 3) / 4;

          return Wrap(
            spacing: spacing,
            runSpacing: 14,
            children: [
              for (var index = 0; index < _actions.length; index++)
                SizedBox(
                  width: itemWidth,
                  child: _QuickAction(
                    icon: _actions[index].icon,
                    label: _actions[index].label,
                    isPrimary: index == 0,
                    onPressed: index == 0
                        ? onPixPressed
                        : () => _showMessage(context, _actions[index].label),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.isPrimary,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool isPrimary;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(NoBankTokens.inputRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: isPrimary ? NoBankTokens.primary : colorScheme.surface,
                  shape: BoxShape.circle,
                  border: isPrimary
                      ? null
                      : Border.all(color: colorScheme.outline),
                  boxShadow: isPrimary
                      ? const [
                          BoxShadow(
                            color: Color(0x4DB3127B),
                            blurRadius: 7,
                            offset: Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: isPrimary ? Colors.white : colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              ExcludeSemantics(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w500,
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

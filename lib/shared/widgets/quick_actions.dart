import 'package:flutter/material.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  static const _actions = <({IconData icon, String label})>[
    (icon: Icons.pix, label: 'Pix'),
    (icon: Icons.receipt_long, label: 'Pagar'),
    (icon: Icons.swap_horiz, label: 'Transferir'),
    (icon: Icons.credit_card, label: 'Cartões'),
  ];

  void _showMessage(BuildContext context, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$action está disponível para demonstração da interface.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 520 ? 4 : 2;
        final width = (constraints.maxWidth - (columns - 1) * 12) / columns;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final action in _actions)
              SizedBox(
                width: width,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 88),
                  child: FilledButton.tonalIcon(
                    onPressed: () => _showMessage(context, action.label),
                    icon: Icon(action.icon),
                    label: Text(action.label),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 20,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

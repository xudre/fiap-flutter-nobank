import 'package:flutter/material.dart';

import '../../theme/nobank_tokens.dart';

class NoBankBottomNavigation extends StatelessWidget {
  const NoBankBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onPixPressed,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onPixPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final navigationIndex = switch (selectedIndex) {
      0 => 0,
      1 => 1,
      2 => 3,
      _ => 4,
    };

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      child: Center(
        heightFactor: 1,
        child: Container(
          width: 362,
          height: 64,
          decoration: BoxDecoration(
            color: colorScheme.surface.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(NoBankTokens.pillRadius),
            border: Border.all(color: colorScheme.outline),
            boxShadow: NoBankTokens.navigationShadow,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(NoBankTokens.pillRadius),
                child: BottomNavigationBar(
                  currentIndex: navigationIndex,
                  onTap: (index) {
                    if (index == 2) {
                      onPixPressed();
                      return;
                    }
                    onDestinationSelected(switch (index) {
                      0 => 0,
                      1 => 1,
                      3 => 2,
                      _ => 3,
                    });
                  },
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home_outlined),
                      activeIcon: Icon(Icons.home_rounded),
                      label: 'Início',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.receipt_long_outlined),
                      activeIcon: Icon(Icons.receipt_long_rounded),
                      label: 'Extrato',
                    ),
                    BottomNavigationBarItem(
                      icon: SizedBox(width: 54, height: 24),
                      label: 'Pix',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.credit_card_outlined),
                      activeIcon: Icon(Icons.credit_card_rounded),
                      label: 'Cartões',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person_outline_rounded),
                      activeIcon: Icon(Icons.person_rounded),
                      label: 'Perfil',
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -10,
                child: Semantics(
                  button: true,
                  label: 'Abrir Pix',
                  child: Tooltip(
                    message: 'Pix',
                    child: InkResponse(
                      onTap: onPixPressed,
                      radius: 32,
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: NoBankTokens.primary,
                          shape: BoxShape.circle,
                          boxShadow: NoBankTokens.buttonShadow,
                        ),
                        child: const Icon(
                          Icons.pix,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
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

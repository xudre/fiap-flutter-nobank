import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../shared/widgets/nobank_bottom_navigation.dart';
import '../../../shared/widgets/nobank_logo.dart';
import '../../cards/presentation/cards_page.dart';
import '../../profile/presentation/profile_page.dart';
import '../../settings/application/settings_controller.dart';
import '../../transactions/presentation/transactions_page.dart';
import 'home_page.dart';

class NoBankShell extends StatelessWidget {
  const NoBankShell({super.key, required this.selectedIndex});

  final int selectedIndex;

  void _selectDestination(BuildContext context, int index) {
    final route = switch (index) {
      0 => AppRoutes.home,
      1 => AppRoutes.transactions,
      2 => AppRoutes.cards,
      _ => AppRoutes.profile,
    };
    context.goNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final pages = [
      HomePage(
        onOpenTransactions: () => context.goNamed(AppRoutes.transactions),
        onOpenPix: () => context.goNamed(AppRoutes.pix),
        showBalance: !settings.hideBalance,
        onToggleBalance: () => settings.setHideBalance(!settings.hideBalance),
      ),
      const TransactionsPage(),
      const CardsPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      extendBody: true,
      appBar: selectedIndex == 0
          ? AppBar(
              title: const NoBankLogo(),
              actions: [
                IconButton(
                  onPressed: () => context.goNamed(AppRoutes.notifications),
                  tooltip: 'Notificações',
                  icon: const Icon(Icons.notifications_none_rounded, size: 20),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: settings.toggleTheme,
                  tooltip: settings.isDarkMode
                      ? 'Usar tema claro'
                      : 'Usar tema escuro',
                  icon: Icon(
                    settings.isDarkMode
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 20),
              ],
            )
          : null,
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: NoBankBottomNavigation(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => _selectDestination(context, index),
        onPixPressed: () => context.goNamed(AppRoutes.pix),
      ),
    );
  }
}

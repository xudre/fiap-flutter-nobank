import 'package:flutter/material.dart';

import '../../../shared/widgets/nobank_bottom_navigation.dart';
import '../../../shared/widgets/nobank_logo.dart';
import '../../transactions/presentation/transactions_page.dart';
import 'home_page.dart';

class NoBankShell extends StatefulWidget {
  const NoBankShell({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<NoBankShell> createState() => _NoBankShellState();
}

class _NoBankShellState extends State<NoBankShell> {
  int _selectedIndex = 0;

  void _selectDestination(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showPixMessage() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Pix disponível para demonstração da interface.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onOpenTransactions: () => _selectDestination(1)),
      const TransactionsPage(),
    ];

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: const NoBankLogo(),
        actions: [
          IconButton(
            onPressed: () {},
            tooltip: 'Notificações',
            icon: const Icon(Icons.notifications_none_rounded, size: 20),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: widget.onToggleTheme,
            tooltip: widget.isDarkMode ? 'Usar tema claro' : 'Usar tema escuro',
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 20,
            ),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NoBankBottomNavigation(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectDestination,
        onPixPressed: _showPixMessage,
      ),
    );
  }
}

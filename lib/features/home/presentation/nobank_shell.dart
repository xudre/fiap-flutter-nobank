import 'package:flutter/material.dart';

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
  static const _wideLayoutBreakpoint = 800.0;
  int _selectedIndex = 0;

  void _selectDestination(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final destinations = const [
      NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Início'),
      NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        label: 'Extrato',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useWideLayout = constraints.maxWidth >= _wideLayoutBreakpoint;
        final pages = [
          HomePage(onOpenTransactions: () => _selectDestination(1)),
          const TransactionsPage(),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Text('NoBank'),
            actions: [
              IconButton(
                onPressed: widget.onToggleTheme,
                tooltip: widget.isDarkMode
                    ? 'Usar tema claro'
                    : 'Usar tema escuro',
                icon: Icon(
                  widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Row(
            children: [
              if (useWideLayout)
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectDestination,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final destination in destinations)
                      NavigationRailDestination(
                        icon: destination.icon,
                        selectedIcon: destination.selectedIcon,
                        label: Text(destination.label),
                      ),
                  ],
                ),
              Expanded(
                child: IndexedStack(index: _selectedIndex, children: pages),
              ),
            ],
          ),
          bottomNavigationBar: useWideLayout
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectDestination,
                  destinations: destinations,
                ),
        );
      },
    );
  }
}

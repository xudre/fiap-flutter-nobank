import 'package:flutter/material.dart';

import 'theme/nobank_theme.dart';

class NoBankApp extends StatefulWidget {
  const NoBankApp({super.key});

  @override
  State<NoBankApp> createState() => _NoBankAppState();
}

class _NoBankAppState extends State<NoBankApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = _themeMode == ThemeMode.dark;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NoBank',
      theme: NoBankTheme.light,
      darkTheme: NoBankTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('NoBank'),
          actions: [
            IconButton(
              onPressed: _toggleTheme,
              tooltip: isDarkMode ? 'Usar tema claro' : 'Usar tema escuro',
              icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            ),
          ],
        ),
        body: const Center(
          child: Text('Projeto NoBank pronto para receber a interface.'),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'features/home/presentation/nobank_shell.dart';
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
      home: NoBankShell(isDarkMode: isDarkMode, onToggleTheme: _toggleTheme),
    );
  }
}

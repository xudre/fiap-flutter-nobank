import 'package:flutter/material.dart';

import 'nobank_tokens.dart';

abstract final class NoBankTheme {
  static ThemeData get light => _buildTheme(Brightness.light);

  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: NoBankTokens.primary,
      onPrimary: Colors.white,
      primaryContainer: isDark
          ? const Color(0xFF3F0A30)
          : const Color(0xFFF9E8F3),
      onPrimaryContainer: isDark
          ? const Color(0xFFFFD7EE)
          : NoBankTokens.primaryDark,
      secondary: NoBankTokens.primaryLight,
      onSecondary: Colors.white,
      secondaryContainer: isDark
          ? const Color(0xFF472038)
          : const Color(0xFFFBEAF5),
      onSecondaryContainer: isDark
          ? const Color(0xFFFFD8ED)
          : NoBankTokens.primaryDark,
      error: const Color(0xFFEF4444),
      onError: Colors.white,
      errorContainer: isDark
          ? const Color(0xFF4A171D)
          : const Color(0xFFFEF2F2),
      onErrorContainer: isDark
          ? const Color(0xFFFFD7D7)
          : const Color(0xFF991B1B),
      surface: isDark ? NoBankTokens.darkSurface : NoBankTokens.surface,
      onSurface: isDark ? NoBankTokens.darkText : NoBankTokens.ebony,
      surfaceContainerLowest: isDark
          ? NoBankTokens.darkBackground
          : NoBankTokens.surface,
      surfaceContainerLow: isDark
          ? NoBankTokens.darkSurface
          : NoBankTokens.surface,
      surfaceContainer: isDark
          ? NoBankTokens.darkSurfaceVariant
          : const Color(0xFFF3F4F6),
      surfaceContainerHigh: isDark
          ? const Color(0xFF272C39)
          : NoBankTokens.athensGray,
      surfaceContainerHighest: isDark
          ? const Color(0xFF343A48)
          : const Color(0xFFD1D5DB),
      onSurfaceVariant: isDark ? NoBankTokens.darkMuted : NoBankTokens.paleSky,
      outline: isDark ? NoBankTokens.darkBorder : NoBankTokens.athensGray,
      outlineVariant: isDark
          ? const Color(0xFF262B37)
          : const Color(0xFFF3F4F6),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: isDark ? NoBankTokens.surface : NoBankTokens.ebony,
      onInverseSurface: isDark ? NoBankTokens.ebony : Colors.white,
      inversePrimary: NoBankTokens.primaryLight,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'DM Sans',
      scaffoldBackgroundColor: isDark
          ? NoBankTokens.darkBackground
          : NoBankTokens.background,
    );

    final textTheme = base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontSize: 38,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.4,
      ),
      headlineLarge: base.textTheme.headlineLarge?.copyWith(
        fontSize: 32,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 14),
      bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 13),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      labelMedium: base.textTheme.labelMedium?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
      labelSmall: base.textTheme.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        toolbarHeight: 64,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NoBankTokens.cardRadius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(40, 40),
          maximumSize: const Size(40, 40),
          backgroundColor: scheme.surface,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 54),
          backgroundColor: NoBankTokens.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: scheme.surfaceContainerHigh,
          disabledForegroundColor: NoBankTokens.grayChateau,
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: NoBankTokens.primary,
          textStyle: textTheme.labelMedium,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 15,
        ),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NoBankTokens.inputRadius),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NoBankTokens.inputRadius),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NoBankTokens.inputRadius),
          borderSide: const BorderSide(color: NoBankTokens.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NoBankTokens.inputRadius),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(NoBankTokens.inputRadius),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: scheme.surface.withValues(alpha: 0.94),
        selectedItemColor: NoBankTokens.primary,
        unselectedItemColor: isDark
            ? NoBankTokens.darkMuted
            : NoBankTokens.grayChateau,
        selectedLabelStyle: textTheme.labelSmall,
        unselectedLabelStyle: textTheme.labelSmall,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? NoBankTokens.darkSurfaceVariant
            : NoBankTokens.ebony,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NoBankTokens.inputRadius),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

abstract final class NoBankTokens {
  static const primary = Color(0xFFB3127B);
  static const primaryDark = Color(0xFF780051);
  static const primaryLight = Color(0xFFD02A97);

  static const ebony = Color(0xFF111827);
  static const oxfordBlue = Color(0xFF374151);
  static const paleSky = Color(0xFF6B7280);
  static const grayChateau = Color(0xFF9CA3AF);
  static const athensGray = Color(0xFFE5E7EB);
  static const background = Color(0xFFF9FAFB);
  static const surface = Color(0xFFFFFFFF);

  static const income = Color(0xFF059669);
  static const incomeSurface = Color(0xFFECFDF5);

  static const darkBackground = Color(0xFF0B0D12);
  static const darkSurface = Color(0xFF151821);
  static const darkSurfaceVariant = Color(0xFF1E2230);
  static const darkBorder = Color(0xFF303645);
  static const darkText = Color(0xFFF9FAFB);
  static const darkMuted = Color(0xFFB8C0CC);

  static const pagePadding = 20.0;
  static const maxContentWidth = 1120.0;
  static const wideLayoutBreakpoint = 800.0;

  static const inputRadius = 16.0;
  static const cardRadius = 20.0;
  static const virtualCardRadius = 24.0;
  static const pillRadius = 999.0;

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  static List<BoxShadow> get cardShadow => const [
    BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
  ];

  static List<BoxShadow> get buttonShadow => const [
    BoxShadow(color: Color(0x4DB3127B), blurRadius: 11, offset: Offset(0, 10)),
  ];

  static List<BoxShadow> get navigationShadow => const [
    BoxShadow(color: Color(0x1F111827), blurRadius: 28, offset: Offset(0, 12)),
  ];
}

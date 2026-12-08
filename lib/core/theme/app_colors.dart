import 'package:material_ui/material_ui.dart';

/// ROBOT IT brand palette.
/// Deep obsidian, electric violet and a small set of neon accents.
abstract final class AppColors {
  static const background = Color(0xFF06050A);
  static const backgroundSoft = Color(0xFF0A0812);
  static const surface = Color(0xFF0F0C18);
  static const card = Color(0xFF15111F);
  static const cardRaised = Color(0xFF1B1629);
  static const cardSoft = Color(0xFF211A33);

  static const primary = Color(0xFF8B5CF6);
  static const primaryDeep = Color(0xFF6D28D9);
  static const primaryBright = Color(0xFFC4A7FF);
  static const primaryWash = Color(0xFF2A1B4A);

  static const cyan = Color(0xFF22D3EE);
  static const cyanDeep = Color(0xFF0891B2);
  static const pink = Color(0xFFF472B6);
  static const amber = Color(0xFFFBBF24);
  static const emerald = Color(0xFF34D399);
  static const rose = Color(0xFFFB7185);
  static const blue = Color(0xFF60A5FA);

  static const text = Color(0xFFF8F6FF);
  static const textSoft = Color(0xFFD8D2E7);
  static const textMuted = Color(0xFFA39BB8);
  static const textFaint = Color(0xFF6F6884);

  static const outline = Color(0xFF2A2340);
  static const outlineSoft = Color(0xFF201A32);
  static const glass = Color(0xFF151020);

  static const lightBackground = Color(0xFFF7F4FC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightOutline = Color(0xFFE6DEF3);
  static const lightText = Color(0xFF171122);
  static const lightTextMuted = Color(0xFF6B6280);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9), Color(0xFF2B1650)],
    stops: [0.0, 0.48, 1.0],
  );

  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFA78BFA), Color(0xFF8B5CF6), Color(0xFF6D28D9)],
  );

  static const electricGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF22D3EE)],
  );

  static const sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF472B6), Color(0xFF8B5CF6)],
  );

  static const emeraldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF34D399), Color(0xFF0891B2)],
  );

  static const glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xCC1B1629), Color(0x99100C18)],
  );

  static const coverGradients = <List<Color>>[
    [Color(0xFF8B5CF6), Color(0xFF4C1D95)],
    [Color(0xFF22D3EE), Color(0xFF0E7490)],
    [Color(0xFFF472B6), Color(0xFF9D174D)],
    [Color(0xFF34D399), Color(0xFF065F46)],
    [Color(0xFFFBBF24), Color(0xFF92400E)],
    [Color(0xFF60A5FA), Color(0xFF1E3A8A)],
    [Color(0xFFFB7185), Color(0xFF881337)],
    [Color(0xFFA78BFA), Color(0xFF5B21B6)],
  ];
}

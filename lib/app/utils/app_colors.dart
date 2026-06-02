import 'package:flutter/material.dart';

class AppColors {
  // === BACKGROUNDS ===
  static const Color background = Color(0xFFF8FAFB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surface2 = Color(0xFFF5F7FA);
  static const Color surface3 = Color(0xFFEEF2F7);

  // === PRIMARY BLUE (Modern Teal-Blue) ===
  static const Color primary = Color(0xFF0D7A8E);
  static const Color primaryLight = Color(0xFF2B9BB5);
  static const Color primaryDark = Color(0xFF055A6B);
  static const Color primaryGlow = Color(0x1A0D7A8E);

  // === ACCENT COLORS (Complementary palette) ===
  static const Color accentBlue = Color(0xFF2B9BB5);
  static const Color accentGreen = Color(0xFF17A697);
  static const Color accentPurple = Color(0xFF7B68BE);
  static const Color accentOrange = Color(0xFFE8994B);
  static const Color accentRed = Color(0xFFE74C3C);

  // === TEXT ===
  static const Color text = Color(0xFF1A2332);
  static const Color textMuted = Color(0xFF5A6B7A);
  static const Color textDim = Color(0xFF8A98A8);
  static const Color textLight = Color(0xFFCDD5E0);

  // Aliases for compatibility
  static const Color textDark = text;
  static const Color textGrey = textMuted;
  static const Color cardBg = surface;

  // === SECONDARY ===
  static const Color secondary = Color(0xFF17A697);
  static const Color secondaryLight = Color(0xFFA8E6DC);
  static const Color accent = accentOrange;

  // === PRIORITY COLORS ===
  static Color priorityHigh = accentRed;
  static Color priorityMedium = accentOrange;
  static Color priorityLow = accentGreen;

  // === GRADIENTS ===
  // === GOLD (compat for UI) ===
  static const Color gold = Color(0xFFFFC857);
  static const Color goldLight = Color(0xFFFFD97A);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [surface, surface2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient buttonGradient = LinearGradient(
    colors: [accentBlue, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // === CATEGORY COLORS ===
  static Map<String, Color> categoryColors = {
    'Work': accentBlue,
    'Personal': accentPurple,
    'Wishlist': accentRed,
    'Study': accentGreen,
    'Health': accentOrange,
  };

  static Map<String, IconData> categoryIcons = {
    'Work': Icons.work_outline,
    'Personal': Icons.person_outline,
    'Wishlist': Icons.favorite_outline,
    'Study': Icons.school_outlined,
    'Health': Icons.favorite_border,
  };
}

import 'package:flutter/material.dart';

/// App theme configuration
class AppTheme {
  AppTheme._();

  // ============ Colors ============

  static const Color primaryColor = Color(0xFF6B4E71);
  static const Color secondaryColor = Color(0xFFD4A574);
  static const Color accentColor = Color(0xFF8B5A2B);

  static const Color backgroundDark = Color(0xFF1A1A2E);
  static const Color surfaceDark = Color(0xFF16213E);
  static const Color cardDark = Color(0xFF0F3460);

  static const Color textPrimary = Color(0xFFE8E8E8);
  static const Color textSecondary = Color(0xFFB8B8B8);

  static const Color healthColor = Color(0xFFE74C3C);
  static const Color armorColor = Color(0xFF3498DB);
  static const Color xpColor = Color(0xFFF39C12);
  static const Color supplyColor = Color(0xFF27AE60);
  static const Color currencyColor = Color(0xFFFFD700);

  static const Color successColor = Color(0xFF2ECC71);
  static const Color warningColor = Color(0xFFF39C12);
  static const Color dangerColor = Color(0xFFE74C3C);

  // ============ Light Theme ============

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      );

  // ============ Dark Theme ============

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundDark,
        colorScheme: ColorScheme.dark(
          primary: primaryColor,
          secondary: secondaryColor,
          surface: surfaceDark,
          error: dangerColor,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: cardDark,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: textPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: secondaryColor,
            side: const BorderSide(color: secondaryColor),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
          headlineMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
          headlineSmall: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: textPrimary,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: textSecondary,
          ),
          bodySmall: TextStyle(
            fontSize: 12,
            color: textSecondary,
          ),
        ),
        iconTheme: const IconThemeData(
          color: textSecondary,
        ),
        dividerTheme: DividerThemeData(
          color: textSecondary.withOpacity(0.2),
          thickness: 1,
        ),
      );

  // ============ Dice Colors ============

  static Color getDiceColor(int value, {bool isMiss = false, bool isCritical = false}) {
    if (isMiss) return dangerColor;
    if (isCritical) return currencyColor;
    if (value >= 5) return successColor;
    return textPrimary;
  }

  // ============ Resource Colors ============

  static Color getResourceColor(String resourceType) {
    switch (resourceType) {
      case 'hp':
        return healthColor;
      case 'armor':
        return armorColor;
      case 'xp':
        return xpColor;
      case 'supply':
        return supplyColor;
      case 'currency':
        return currencyColor;
      default:
        return textSecondary;
    }
  }
}

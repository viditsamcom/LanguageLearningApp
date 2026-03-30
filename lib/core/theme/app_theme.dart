import 'package:flutter/material.dart';

class AppTheme {
  // Primary colors
  static const Color primaryGreen = Color(0xFF58CC02);
  static const Color darkGreen = Color(0xFF4BAC00);
  static const Color lightGreen = Color(0xFF7ED321);

  // Dark theme background
  static const Color darkBg = Color(0xFF131F24);
  static const Color darkCard = Color(0xFF1B2B32);
  static const Color darkSurface = Color(0xFF233A44);

  // Accent colors
  static const Color goldYellow = Color(0xFFFFC800);
  static const Color streakOrange = Color(0xFFFF9600);
  static const Color gemBlue = Color(0xFF1CB0F6);
  static const Color heartPink = Color(0xFFFF4B4B);
  static const Color lightningPurple = Color(0xFFCE82FF);

  // State colors
  static const Color correctGreen = Color(0xFF58CC02);
  static const Color incorrectRed = Color(0xFFFF4B4B);
  static const Color lockedGrey = Color(0xFF3C3C3C);
  static const Color lockedNodeGrey = Color(0xFF37464F);

  // Reward/Treasure colors
  static const Color treasurePurple = Color(0xFF4A1A7A);
  static const Color treasureDarkPurple = Color(0xFF2D0F4A);
  static const Color treasureGold = Color(0xFFFFD700);

  // Text colors
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textGrey = Color(0xFF8A9BA8);
  static const Color textDarkGrey = Color(0xFF56707C);

  // Check button
  static const Color checkButtonInactive = Color(0xFF37464F);
  static const Color checkButtonActive = Color(0xFF58CC02);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      colorScheme: const ColorScheme.dark(
        primary: primaryGreen,
        secondary: goldYellow,
        surface: darkBg,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg,
        foregroundColor: textWhite,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkBg,
        selectedItemColor: primaryGreen,
        unselectedItemColor: textGrey,
      ),
    );
  }
}

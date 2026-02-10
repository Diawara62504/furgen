import 'package:flutter/material.dart';

class AppTheme {
  // Couleurs "Mushaf"
  static const Color mushafGreen = Color(0xFF006C35);
  static const Color mushafCream = Color(0xFFFFFBF0);
  static const Color mushafGold = Color(0xFFD4AF37);
  static const Color mushafBlack = Color(0xFF000000); // Pour le texte sacré

  static const Color darkBackground = Color(0xFF151515); // Noir doux
  static const Color darkSurface = Color(0xFF202020);
  static const Color darkText = Color(0xFFEFEFEF); // Blanc cassé, pas gris

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: mushafGreen,
      scaffoldBackgroundColor: mushafCream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: mushafGreen,
        brightness: Brightness.light,
        surface: const Color(0xFFFFFEF9), // Blanc cassé chaud
        onSurface: Colors.black87,
        primary: mushafGreen,
        secondary: mushafGold,
        onSecondary: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: mushafCream,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        iconTheme: IconThemeData(color: mushafGreen),
        titleTextStyle: TextStyle(
          color: mushafGreen,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          fontFamily: 'Amiri', // Police titre cohérente
        ),
      ),
      cardTheme: const CardThemeData(
        color: Color(0xFFFFFEF9), // Blanc cassé chaud pour les cartes
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.black87),
        bodyMedium: TextStyle(color: Colors.black87),
      ),
      // Style spécifique pour les textes coraniques (sera surchargé localement mais base ici)
      dividerTheme: DividerThemeData(
        color: mushafGold.withOpacity(0.2),
        thickness: 1,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: mushafGreen,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: mushafGreen,
        brightness: Brightness.dark,
        surface: darkSurface,
        onSurface: darkText,
        primary: const Color(0xFF4CAF50), // Vert plus clair pour dark mode
        secondary: mushafGold,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          fontFamily: 'Amiri',
        ),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white70),
        bodyMedium: TextStyle(color: Colors.white70),
      ),
      dividerTheme: DividerThemeData(
        color: mushafGold.withOpacity(0.1),
        thickness: 1,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Psychology-based color palette
  static const Color primaryRed = Color(0xFFFF4757);    // Energy, excitement
  static const Color primaryGreen = Color(0xFF2ED573);  // Success, growth
  static const Color gold = Color(0xFFFFA502);          // Victory, reward
  static const Color purple = Color(0xFF5352ED);        // Premium, luxury
  static const Color blue = Color(0xFF1E90FF);          // Trust, focus
  static const Color darkBg = Color(0xFF1e1e2e);        // Depth, immersion
  static const Color darkSurface = Color(0xFF2d2d44);   // Sophistication
  
  // Gradient backgrounds
  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1e1e2e),
      Color(0xFF2d2d44),
      Color(0xFF1e1e2e),
    ],
  );
  
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFFA502), Color(0xFFFFD700)],
  );

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: gold,
      scaffoldBackgroundColor: darkBg,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        secondary: purple,
        surface: darkSurface,
        error: primaryRed,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(const TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
        headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
        bodyLarge: TextStyle(fontSize: 16, color: Colors.white70),
      )),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 8,
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
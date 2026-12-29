import 'package:flutter/material.dart';

class ColorPalette {

    // 🎨 YOUR CUSTOM GAME COLORS
  static const Color deepSpaceBlue = Color(0xFF0B3954);   // Background
  static const Color paleSky = Color(0xFFBFD7EA);         // Board & Pieces
  static const Color vibrantCoral = Color(0xFFFF6663);    // X & O Text
  static const Color selectionGold = Color(0xFFFFEF9F);   // Selected Piece Glow

  
  // Primary Colors - Vibrant & Energetic
  static const Color primaryPurple = Color(0xFF6C63FF);
  static const Color primaryPink = Color(0xFFFF6584);
  static const Color primaryBlue = Color(0xFF4ECDC4);
  static const Color primaryYellow = Color(0xFFFFE66D);
  static const Color primaryOrange = Color(0xFFFF9F45);
  
  // Gradient Colors
  static const Color gradientStart = Color(0xFF1A1A2E);
  static const Color gradientMid = Color(0xFF16213E);
  static const Color gradientEnd = Color(0xFF0F3460);
  
  // Accent Colors
  static const Color accentGold = Color(0xFFFFD700);
  static const Color accentCyan = Color(0xFF00FFF5);
  static const Color accentMagenta = Color(0xFFFF00FF);
  
  // Game Piece Colors
  static const Color playerX = Color(0xFFFF4757);
  static const Color playerO = Color(0xFF2ED573);
  
  // UI Colors
  static const Color surfaceDark = Color(0xFF2D3436);
  static const Color surfaceLight = Color(0xFF636E72);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textGray = Color(0xFFB2BEC3);
  
  // Gradients
  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientMid, gradientEnd],
  );
  
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [primaryPurple, primaryPink],
  );
  
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFE082), Color(0xFFFFB300), Color(0xFFFFE082)],
  );
  
  static const LinearGradient xPieceGradient = LinearGradient(
    colors: [Color(0xFFFF6B6B), Color(0xFFEE5A5A)],
  );
  
  static const LinearGradient oPieceGradient = LinearGradient(
    colors: [Color(0xFF55E6C1), Color(0xFF25CCB4)],
  );
}
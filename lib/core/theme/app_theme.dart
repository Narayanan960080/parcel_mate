import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors
  static const Color primaryBg = Color(0xFF0F1923);   // Deep navy
  static const Color cardBg = Color(0xFF1A2A38);      // Card background
  static const Color accentGold = Color(0xFFFFD166);  // Gold — primary CTA
  static const Color accentGreen = Color(0xFF2ECC71); // Success / delivered
  static const Color accentBlue = Color(0xFFAED9E0);  // Subtitle text
  static const Color mutedText = Color(0xFF7FA3B8);   // Muted text
  static const Color borderColor = Color(0xFF2A3D50); // Card borders
  static const Color gradientStart = Color(0xFF203A43);
  static const Color gradientEnd = Color(0xFF2C5364);
  static const Color errorRed = Color(0xFFC0392B);
  static const Color inputBg = Color(0xFF1E2D3D);

  static LinearGradient get backgroundGradient => const LinearGradient(
        colors: [gradientStart, gradientEnd],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );

  static LinearGradient get splashGradient => const LinearGradient(
        colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );

  // Typography
  static TextStyle get displayStyle => GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: accentGold,
      );

  static TextStyle get titleStyle => GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      );

  static TextStyle get bodyStyle => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: Colors.white,
      );

  static TextStyle get captionStyle => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: mutedText,
      );

  static TextStyle get labelStyle => GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: accentBlue,
        letterSpacing: 0.8,
      );

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: primaryBg,
      primaryColor: accentGold,
      hintColor: mutedText,
      dividerColor: borderColor,
      appBarTheme: AppBarTheme(
        backgroundColor: primaryBg,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: titleStyle,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      textTheme: TextTheme(
        displayLarge: displayStyle,
        titleLarge: titleStyle,
        bodyLarge: bodyStyle,
        bodyMedium: bodyStyle,
        bodySmall: captionStyle,
        labelLarge: labelStyle,
      ),
      colorScheme: const ColorScheme.dark(
        primary: accentGold,
        secondary: accentBlue,
        background: primaryBg,
        surface: cardBg,
        error: errorRed,
      ),
    );
  }
}

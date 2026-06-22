import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ─────────────────────────────────────────────────────────────────────────
  // DARK PALETTE
  // ─────────────────────────────────────────────────────────────────────────
  static const Color primaryBg    = Color(0xFF0F1923); // Deep navy
  static const Color cardBg       = Color(0xFF1A2A38); // Card background
  static const Color accentGold   = Color(0xFFFFD166); // Gold — primary CTA
  static const Color accentGreen  = Color(0xFF2ECC71); // Success / delivered
  static const Color accentBlue   = Color(0xFFAED9E0); // Subtitle text
  static const Color mutedText    = Color(0xFF7FA3B8); // Muted text
  static const Color borderColor  = Color(0xFF2A3D50); // Card borders
  static const Color gradientStart= Color(0xFF203A43);
  static const Color gradientEnd  = Color(0xFF2C5364);
  static const Color errorRed     = Color(0xFFC0392B);
  static const Color inputBg      = Color(0xFF1E2D3D);

  // ─────────────────────────────────────────────────────────────────────────
  // LIGHT PALETTE
  // ─────────────────────────────────────────────────────────────────────────
  static const Color lightPrimaryBg     = Color(0xFFF7F8FC);
  static const Color lightCardBg        = Color(0xFFFFFFFF);
  static const Color lightInputBg       = Color(0xFFFFFFFF);
  static const Color lightBorderColor   = Color(0xFFE2E4EC);
  static const Color lightAccentGold    = Color(0xFFF5B922);
  static const Color lightOnSurface     = Color(0xFF1A1A2E);
  static const Color lightMutedText     = Color(0xFF888888);
  static const Color lightLabelCaps     = Color(0xFFAAB0C0);
  static const Color lightHintText      = Color(0xFFBBC0D0);
  static const Color lightAccentGreen   = Color(0xFF0F7A45);
  static const Color lightSuccessBg     = Color(0xFFEAF7F2);
  static const Color lightSuccessBorder = Color(0xFFB2E0CF);
  static const Color lightBadgeTransitBg   = Color(0xFFFFF3D4);
  static const Color lightBadgeTransitText = Color(0xFFB07A00);
  static const Color lightBadgeDoneBg      = Color(0xFFE2F7EE);
  static const Color lightBadgeDoneText    = Color(0xFF0F7A45);
  static const Color lightDropdownSelectedBg = Color(0xFFFFF9EC);
  static const Color lightSwapButtonBg       = Color(0xFFFFF3D4);
  static const Color lightEmptyIconBg        = Color(0xFFF0F1F7);
  static const Color lightEmptyIconColor     = Color(0xFFBBC0D0);
  static const Color lightGradientStart = Color(0xFFE8ECF5);
  static const Color lightGradientEnd   = Color(0xFFD4D9EA);
  static const Color lightAccentBlue    = Color(0xFFAAB0C0);

  static LinearGradient get backgroundGradient => const LinearGradient(
        colors: [gradientStart, gradientEnd],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );

  static LinearGradient get lightBackgroundGradient => const LinearGradient(
        colors: [lightGradientStart, lightGradientEnd],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );

  static LinearGradient get splashGradient => const LinearGradient(
        colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );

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
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: cardBg,
        selectedItemColor: accentGold,
        unselectedItemColor: mutedText,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: borderColor),
        ),
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputBg,
        hintStyle: GoogleFonts.poppins(color: mutedText, fontSize: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderColor, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: accentGold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: errorRed, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: errorRed, width: 2),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentGold;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(primaryBg),
        side: const BorderSide(color: mutedText, width: 1.5),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentGold;
          return mutedText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accentGold.withValues(alpha: 0.4);
          }
          return mutedText.withValues(alpha: 0.3);
        }),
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
        surface: cardBg,
        error: errorRed,
        onPrimary: primaryBg,
        onSurface: Colors.white,
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightPrimaryBg,
      cardColor: lightCardBg,
      dividerColor: lightBorderColor,
      primaryColor: lightAccentGold,
      hintColor: lightHintText,

      appBarTheme: AppBarTheme(
        backgroundColor: lightPrimaryBg,
        foregroundColor: lightOnSurface,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: lightOnSurface,
        ),
        iconTheme: const IconThemeData(color: lightOnSurface),
        shape: const Border(
          bottom: BorderSide(color: lightBorderColor, width: 0.5),
        ),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: lightCardBg,
        selectedItemColor: lightAccentGold,
        unselectedItemColor: lightOnSurface,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontWeight: FontWeight.w400,
          fontSize: 11,
        ),
      ),

      cardTheme: CardThemeData(
        color: lightCardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: lightBorderColor, width: 0.5),
        ),
        elevation: 0,
        shadowColor: Colors.transparent,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightCardBg,
        hintStyle: GoogleFonts.poppins(color: lightHintText, fontSize: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: lightBorderColor, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: lightAccentGold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: errorRed, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: errorRed, width: 2),
        ),
        labelStyle: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: lightLabelCaps,
          letterSpacing: 0.8,
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return lightAccentGold;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: const BorderSide(color: lightHintText, width: 1.5),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return lightAccentGold;
          return lightHintText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return lightAccentGold.withValues(alpha: 0.4);
          }
          return lightHintText.withValues(alpha: 0.3);
        }),
      ),

      textTheme: TextTheme(
        displayLarge: GoogleFonts.poppins(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: lightAccentGold,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: lightOnSurface,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: lightOnSurface,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: lightOnSurface,
        ),
        bodySmall: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: lightMutedText,
        ),
        labelLarge: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: lightLabelCaps,
          letterSpacing: 0.8,
        ),
      ),

      colorScheme: const ColorScheme.light(
        primary: lightAccentGold,
        onPrimary: lightOnSurface,
        secondary: lightAccentBlue,
        surface: lightCardBg,
        onSurface: lightOnSurface,
        error: errorRed,
        onSecondary: Colors.white,
      ),
    );
  }
}

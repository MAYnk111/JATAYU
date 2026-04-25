import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Reference dark teal palette
  static const Color medicalBg = Color(0xFF032A3A);
  static const Color medicalSurface = Color(0xFF0A3A4E);
  static const Color medicalElevated = Color(0xFF0D465C);
  static const Color primaryAccent = Color(0xFF18C4B8);
  static const Color textPrimary = Color(0xFFE9F7F7);
  static const Color textSecondary = Color(0xFF93B9BC);

  // Status Colors
  static const Color statusStable = Color(0xFF2CD58B);
  static const Color statusWarning = Color(0xFFF0B44C);
  static const Color statusCritical = Color(0xFFFF6A61);

  // Emergency Colors
  static const Color sosRed = Color(0xFFE54545);
  static const Color alertRed = Color(0xFFE54545);

  // Wellness section follows same dark palette in reference
  static const Color wellnessBg = medicalBg;
  static const Color wellnessCard = medicalSurface;
  static const Color wellnessGold = primaryAccent;
  static const Color wellnessText = textPrimary;

  static const LinearGradient pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF042F42), Color(0xFF032836), Color(0xFF042430)],
  );

  static const double cardRadius = 16;

  static const BoxShadow softShadow = BoxShadow(
    color: Color(0x3D001018),
    blurRadius: 12,
    offset: Offset(0, 6),
  );

  // ========== MEDICAL THEME (80% of app) ==========
  static ThemeData getMedicalTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: medicalBg,
      colorScheme: ColorScheme.dark(
        brightness: Brightness.dark,
        primary: primaryAccent,
        surface: medicalSurface,
        surfaceContainer: medicalElevated,
        background: medicalBg,
        onBackground: textPrimary,
        onSurface: textPrimary,
        error: statusCritical,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.poppins(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        displayMedium: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        displaySmall: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        headlineSmall: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleMedium: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: textPrimary,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: textSecondary,
        ),
        labelMedium: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: textSecondary,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: medicalBg,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: textPrimary),
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: const Color(0xFF082E3D),
        selectedItemColor: primaryAccent,
        unselectedItemColor: textSecondary,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
      ),
      cardTheme: CardThemeData(
        color: medicalSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: medicalElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryAccent, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: textSecondary, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryAccent, width: 2),
        ),
        hintStyle: GoogleFonts.poppins(color: textSecondary),
        labelStyle: GoogleFonts.poppins(color: textPrimary),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: sosRed,
        foregroundColor: Colors.white,
        elevation: 10,
        shape: const CircleBorder(),
      ),
    );
  }

  // ========== WELLNESS THEME (MEDITATION ONLY) ==========
  static ThemeData getWellnessTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: wellnessBg,
      colorScheme: ColorScheme.light(
        brightness: Brightness.light,
        primary: wellnessGold,
        surface: wellnessCard,
        background: wellnessBg,
        onBackground: wellnessText,
        onSurface: wellnessText,
      ),
      textTheme: TextTheme(
        displayMedium: GoogleFonts.poppins(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: wellnessText,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: wellnessText,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: wellnessText,
        ),
      ),
      cardTheme: CardThemeData(
        color: wellnessCard,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFF050505);
  static const Color surface = Color(0xFF0D0D0D);
  static const Color card = Color(0xFF151515);
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFF8E8E8E);

  static const Color weak = Color(0xFF8B0000);
  static const Color weakGlow = Color(0xFFFF1111);
  static const Color medium = Color(0xFFD97706);
  static const Color mediumGlow = Color(0xFFFFAA00);
  static const Color strong = Color(0xFF16A34A);
  static const Color strongGlow = Color(0xFF00FF66);
  static const Color legendary = Color(0xFF00E676);
  static const Color legendaryGlow = Color(0xFF00FFCC);
  static const Color legendaryAlt = Color(0xFF7C3AED);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          surface: AppColors.surface,
          primary: AppColors.legendary,
        ),
        textTheme: GoogleFonts.cinzelTextTheme(
          const TextTheme(
            displayLarge: TextStyle(color: AppColors.textPrimary),
            displayMedium: TextStyle(color: AppColors.textPrimary),
            bodyLarge: TextStyle(color: AppColors.textPrimary),
            bodyMedium: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );

  static TextStyle get titleStyle => GoogleFonts.cinzel(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        letterSpacing: 6,
      );

  static TextStyle get feedStyle => GoogleFonts.cinzel(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: 4,
      );

  static TextStyle get strengthLabelStyle => GoogleFonts.cinzel(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 8,
      );

  static TextStyle get passwordStyle => GoogleFonts.sourceCodePro(
        fontSize: 16,
        color: AppColors.textPrimary,
        letterSpacing: 2,
      );
}

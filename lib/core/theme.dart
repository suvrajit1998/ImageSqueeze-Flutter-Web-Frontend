import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Palette ───────────────────────────────────────────────────────
class AppColors {
  // Backgrounds
  static const bg = Color(0xFF0A0F1E);
  static const surface = Color(0xFF111827);
  static const surfaceElevated = Color(0xFF1C2537);
  static const surfaceBorder = Color(0xFF1E2A3D);

  // Brand
  static const violet = Color(0xFF7C3AED);
  static const violetLight = Color(0xFF9D5CF6);
  static const violetDim = Color(0xFF2D1657);
  static const cyan = Color(0xFF06B6D4);
  static const cyanDim = Color(0xFF0B3A45);

  // Semantic
  static const success = Color(0xFF10B981);
  static const successDim = Color(0xFF064E3B);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);

  // Text
  static const textPrimary = Color(0xFFF8FAFC);
  static const textSecondary = Color(0xFF94A3B8);
  static const textMuted = Color(0xFF475569);
}

// ── Typography ────────────────────────────────────────────────────
class AppText {
  static TextTheme get textTheme => TextTheme(
        displayLarge: _display(48),
        displayMedium: _display(36),
        displaySmall: _display(28),
        headlineLarge: _heading(24),
        headlineMedium: _heading(20),
        headlineSmall: _heading(18),
        titleLarge: _title(16),
        titleMedium: _title(14),
        bodyLarge: _body(16),
        bodyMedium: _body(14),
        bodySmall: _body(12),
        labelLarge: _label(14),
        labelMedium: _label(12),
        labelSmall: _label(11),
      );

  static TextStyle _display(double size) => TextStyle(
        fontFamily: GoogleFonts.spaceGrotesk().fontFamily,
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
        height: 1.1,
      );

  static TextStyle _heading(double size) => TextStyle(
        fontFamily: GoogleFonts.spaceGrotesk().fontFamily,
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
      );

  static TextStyle _title(double size) => TextStyle(
        fontFamily: GoogleFonts.spaceGrotesk().fontFamily,
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      );

  static TextStyle _body(double size) => TextStyle(
        fontFamily: 'Inter',
        fontSize: size,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.6,
      );

  static TextStyle _label(double size) => TextStyle(
        fontFamily: 'Inter',
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
        letterSpacing: 0.2,
      );
}

// ── Theme ─────────────────────────────────────────────────────────
class AppTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.violet,
          secondary: AppColors.cyan,
          surface: AppColors.surface,
          error: AppColors.danger,
          onPrimary: AppColors.textPrimary,
          onSurface: AppColors.textPrimary,
        ),
        textTheme: AppText.textTheme,
        dividerColor: AppColors.surfaceBorder,
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.surfaceBorder, width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceElevated,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.surfaceBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.surfaceBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.violet, width: 1.5),
          ),
          hintStyle: const TextStyle(color: AppColors.textMuted),
          labelStyle: const TextStyle(color: AppColors.textSecondary),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.violet,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: TextStyle(
              fontFamily: GoogleFonts.spaceGrotesk().fontFamily,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.violetLight,
            textStyle: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
      );
}

// ── Spacing ───────────────────────────────────────────────────────
class Spacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

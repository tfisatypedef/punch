import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';

class AppTheme {
  static ThemeData dark() {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: Neon.background,
      fontFamily: 'Inter',
    );

    final textTheme = GoogleFonts.interTextTheme(base.textTheme)
        .apply(
          bodyColor: Neon.textBase,
          displayColor: Neon.textOnSurface,
        )
        .copyWith(
          titleLarge: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Neon.textOnSurface,
          ),
          titleMedium: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Neon.textOnSurface,
          ),
          bodyLarge: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Neon.textBase,
          ),
          bodyMedium: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Neon.textBase,
          ),
          labelLarge: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Neon.textOnPrimary,
          ),
          labelMedium: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Neon.textOnSurface,
          ),
          labelSmall: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Neon.textSecondary,
          ),
        );

    final colorScheme = const ColorScheme.dark(
      primary: Neon.primary,
      onPrimary: Neon.textOnPrimary,
      secondary: Neon.secondary,
      onSecondary: Neon.textOnSurface,
      surface: Neon.surfaceBase,
      onSurface: Neon.textOnSurface,
      error: Neon.danger,
      onError: Neon.textOnSurface,
      outline: Neon.outlineDecorative,
      surfaceContainerHighest: Neon.surfaceHighest,
    );

    return base.copyWith(
      colorScheme: colorScheme,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Neon.surfaceLowest,
        foregroundColor: Neon.textOnSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Neon.surfaceHighest,
        hintStyle: const TextStyle(color: Neon.neutral400),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSize.md, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSize.controlRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSize.controlRadius),
          borderSide: const BorderSide(color: Neon.outlineDecorative),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSize.controlRadius),
          borderSide: const BorderSide(color: Neon.primary, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Neon.primary,
          foregroundColor: Neon.textOnPrimary,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSize.controlRadius),
          ),
        ),
      ),
      dividerColor: Neon.outlineDecorative,
      iconTheme: const IconThemeData(color: Neon.textOnSurface),
    );
  }
}

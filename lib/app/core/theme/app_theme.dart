import 'package:flutter/material.dart';

import 'app_spacing.dart';

/// Material themes for the white/orange light palette and black/orange dark
/// palette. Screen-level design tokens are kept in [AppColors].
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(dark: false);
  static ThemeData get dark => _build(dark: true);

  static ThemeData _build({required bool dark}) {
    const orangeLight = Color(0xFFF47721);
    const orangeDark = Color(0xFFFF9148);
    final orange = dark ? orangeDark : orangeLight;
    final background = dark ? const Color(0xFF000000) : Colors.white;
    final surface = dark ? const Color(0xFF101010) : Colors.white;
    final softSurface = dark
        ? const Color(0xFF211D1A)
        : const Color(0xFFFFF3E9);
    final border = dark ? const Color(0xFF3A322D) : const Color(0xFFEDE2D9);
    final primaryText = dark
        ? const Color(0xFFF8F6F4)
        : const Color(0xFF111111);
    final secondaryText = dark
        ? const Color(0xFFB9B0A8)
        : const Color(0xFF6E6A63);

    final scheme = dark
        ? ColorScheme.dark(
            primary: orange,
            onPrimary: const Color(0xFF1B1008),
            secondary: const Color(0xFFF4F1EE),
            onSecondary: const Color(0xFF111111),
            surface: surface,
            onSurface: primaryText,
            error: const Color(0xFFFF8E82),
            onError: const Color(0xFF210B08),
          )
        : ColorScheme.light(
            primary: orange,
            onPrimary: const Color(0xFF111111),
            secondary: const Color(0xFF282725),
            onSecondary: Colors.white,
            surface: surface,
            onSurface: const Color(0xFF282725),
            error: const Color(0xFFB8473A),
            onError: Colors.white,
          );

    final base = dark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontSize: 34,
          height: 38 / 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          color: primaryText,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          height: 32 / 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: primaryText,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          height: 28 / 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: primaryText,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          height: 22 / 16,
          fontWeight: FontWeight.w700,
          color: primaryText,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          height: 22 / 15,
          fontWeight: FontWeight.w400,
          color: dark ? const Color(0xFFF4F1EE) : const Color(0xFF282725),
        ),
        labelLarge: TextStyle(
          fontSize: 13,
          height: 16 / 13,
          fontWeight: FontWeight.w600,
          color: primaryText,
        ),
        bodySmall: TextStyle(
          fontSize: 11,
          height: 14 / 11,
          fontWeight: FontWeight.w500,
          color: secondaryText,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(
          color: secondaryText,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: orange, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFB8473A)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: dark
            ? const Color(0xFF211D1A)
            : const Color(0xFF111111),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? orange : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? orange.withValues(alpha: 0.35)
              : softSurface,
        ),
        trackOutlineColor: WidgetStateProperty.all(border),
      ),
    );
  }
}

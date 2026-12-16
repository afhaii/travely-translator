import 'package:flutter/material.dart';

/// App palette. Surface and text colors follow the selected app theme;
/// orange remains the brand accent in both modes.
class AppColors {
  AppColors._();

  static bool isDarkMode = false;

  /// Ensures a screen rebuilds when the selected Material theme changes.
  static void syncWith(BuildContext context) {
    isDarkMode = Theme.of(context).brightness == Brightness.dark;
  }

  static Color get ink950 =>
      isDarkMode ? const Color(0xFFF4F1EE) : const Color(0xFF282725);
  static Color get ink900 =>
      isDarkMode ? const Color(0xFFF8F6F4) : const Color(0xFF111111);
  static Color get mutedText =>
      isDarkMode ? const Color(0xFFB9B0A8) : const Color(0xFF6E6A63);

  static Color get surfaceCream =>
      isDarkMode ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
  static Color get surfaceWhite =>
      isDarkMode ? const Color(0xFF101010) : const Color(0xFFFFFFFF);
  static Color get surfaceSoft =>
      isDarkMode ? const Color(0xFF211D1A) : const Color(0xFFFFF3E9);
  static Color get surfaceBorder =>
      isDarkMode ? const Color(0xFF3A322D) : const Color(0xFFEDE2D9);
  static Color get darkPanel =>
      isDarkMode ? const Color(0xFF090909) : const Color(0xFF1E1D1B);

  static Color get accentOrange =>
      isDarkMode ? const Color(0xFFFF9148) : const Color(0xFFF47721);
  static Color get accentSoft =>
      isDarkMode ? const Color(0xFF34251D) : const Color(0xFFFFF3E9);
  static Color get accentWarm =>
      isDarkMode ? const Color(0xFF573018) : const Color(0xFFF6D9BE);

  static Color get statusSuccess =>
      isDarkMode ? const Color(0xFF68C9A4) : const Color(0xFF2E8B6D);
  static Color get statusSuccessSoft =>
      isDarkMode ? const Color(0xFF18352B) : const Color(0xFFE3F2EC);
  static Color get statusError =>
      isDarkMode ? const Color(0xFFFF8E82) : const Color(0xFFB8473A);
  static Color get statusErrorSoft =>
      isDarkMode ? const Color(0xFF3A211F) : const Color(0xFFF9E6E4);
}

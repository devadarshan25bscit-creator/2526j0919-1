import 'package:flutter/material.dart';

/// Accessible blue, white, and indigo color palette for Formly.
///
/// Foreground/background pairings are tuned to meet WCAG AA contrast
/// (>= 4.5:1 for normal text, >= 3:1 for large text and UI controls).
abstract final class AppColors {
  // Brand Indigo scale
  static const Color indigo50 = Color(0xFFEEF2FF);
  static const Color indigo100 = Color(0xFFE0E7FF);
  static const Color indigo200 = Color(0xFFC7D2FE);
  static const Color indigo300 = Color(0xFFA5B4FC);
  static const Color indigo400 = Color(0xFF818CF8);
  static const Color indigo500 = Color(0xFF6366F1);
  static const Color indigo600 = Color(0xFF4F46E5);
  static const Color indigo700 = Color(0xFF4338CA);
  static const Color indigo800 = Color(0xFF3730A3);

  // Brand Blue scale
  static const Color blue50 = Color(0xFFEFF6FF);
  static const Color blue100 = Color(0xFFDBEAFE);
  static const Color blue200 = Color(0xFFBFDBFE);
  static const Color blue300 = Color(0xFF93C5FD);
  static const Color blue500 = Color(0xFF3B82F6);
  static const Color blue600 = Color(0xFF2563EB);
  static const Color blue700 = Color(0xFF1D4ED8);
  static const Color blue800 = Color(0xFF1E40AF);

  // Pure White & Cool Slate Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightBackground = Color(0xFFF5F8FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFF0F4FC);
  static const Color lightBorder = Color(0xFFDDE5F4);
  static const Color lightBorderStrong = Color(0xFFC4D1E8);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextTertiary = Color(0xFF64748B);

  // Deep Indigo-Slate Dark Neutrals
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF131C31);
  static const Color darkSurfaceMuted = Color(0xFF1A2540);
  static const Color darkBorder = Color(0xFF243352);
  static const Color darkBorderStrong = Color(0xFF33476E);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextTertiary = Color(0xFF94A3B8);

  // Semantic foreground/background pairs (Light)
  static const Color successLightFg = Color(0xFF15803D);
  static const Color successLightBg = Color(0xFFDCFCE7);
  static const Color warningLightFg = Color(0xFFB45309);
  static const Color warningLightBg = Color(0xFFFEF3C7);
  static const Color dangerLightFg = Color(0xFFB91C1C);
  static const Color dangerLightBg = Color(0xFFFEE2E2);
  static const Color infoLightFg = Color(0xFF1D4ED8);
  static const Color infoLightBg = Color(0xFFDBEAFE);
  static const Color neutralLightFg = Color(0xFF475569);
  static const Color neutralLightBg = Color(0xFFEEF2F7);

  // Semantic foreground/background pairs (Dark)
  static const Color successDarkFg = Color(0xFF4ADE80);
  static const Color successDarkBg = Color(0xFF113825);
  static const Color warningDarkFg = Color(0xFFFBBF24);
  static const Color warningDarkBg = Color(0xFF3D280A);
  static const Color dangerDarkFg = Color(0xFFF87171);
  static const Color dangerDarkBg = Color(0xFF42171A);
  static const Color infoDarkFg = Color(0xFF93C5FD);
  static const Color infoDarkBg = Color(0xFF172D5C);
  static const Color neutralDarkFg = Color(0xFFCBD5E1);
  static const Color neutralDarkBg = Color(0xFF24324B);

  // Signature Indigo -> Blue gradient
  static const LinearGradient brandGradientLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [indigo700, indigo600, blue600],
  );

  static const LinearGradient brandGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF312E81), Color(0xFF3730A3), Color(0xFF1E40AF)],
  );
}

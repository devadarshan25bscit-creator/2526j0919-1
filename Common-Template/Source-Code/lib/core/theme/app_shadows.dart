import 'package:flutter/material.dart';

/// Soft, layered elevation shadows tuned for light and dark surfaces.
abstract final class AppShadows {
  static List<BoxShadow> card(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const [
        BoxShadow(
          color: Color(0x47000000),
          blurRadius: 14,
          offset: Offset(0, 6),
        ),
        BoxShadow(
          color: Color(0x24000000),
          blurRadius: 4,
          offset: Offset(0, 2),
        ),
      ];
    }

    return const [
      BoxShadow(
        color: Color(0x121E3A8A),
        blurRadius: 16,
        offset: Offset(0, 6),
      ),
      BoxShadow(
        color: Color(0x0A0F172A),
        blurRadius: 4,
        offset: Offset(0, 1),
      ),
    ];
  }

  static List<BoxShadow> elevated(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const [
        BoxShadow(
          color: Color(0x5C000000),
          blurRadius: 24,
          offset: Offset(0, 12),
        ),
      ];
    }

    return const [
      BoxShadow(
        color: Color(0x1A1D4ED8),
        blurRadius: 24,
        offset: Offset(0, 10),
      ),
      BoxShadow(
        color: Color(0x0F0F172A),
        blurRadius: 6,
        offset: Offset(0, 2),
      ),
    ];
  }

  static List<BoxShadow> brandGlow(Color color) {
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.28),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
    ];
  }
}

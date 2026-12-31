import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/app_colors.dart';
import 'package:formly/core/theme/app_typography.dart';
import 'package:formly/core/theme/formly_palette.dart';

/// Builds Formly's accessible blue, white, and indigo Material 3 themes,
/// including enhanced high-contrast light and dark variants and accessible
/// touch-target defaults.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light, highContrast: false);
  static ThemeData get dark => _build(Brightness.dark, highContrast: false);
  static ThemeData get lightHighContrast =>
      _build(Brightness.light, highContrast: true);
  static ThemeData get darkHighContrast =>
      _build(Brightness.dark, highContrast: true);

  static ThemeData _build(
    Brightness brightness, {
    required bool highContrast,
  }) {
    final isDark = brightness == Brightness.dark;
    final basePalette = isDark ? FormlyPalette.dark : FormlyPalette.light;

    final background = isDark
        ? (highContrast ? const Color(0xFF050811) : AppColors.darkBackground)
        : (highContrast ? AppColors.white : AppColors.lightBackground);
    final surface = isDark
        ? (highContrast ? const Color(0xFF0F172A) : AppColors.darkSurface)
        : AppColors.lightSurface;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? (highContrast ? const Color(0xFFE2E8F0) : AppColors.darkTextSecondary)
        : (highContrast ? const Color(0xFF1E293B) : AppColors.lightTextSecondary);
    final textTertiary = isDark
        ? (highContrast ? const Color(0xFFCBD5E1) : AppColors.darkTextTertiary)
        : (highContrast ? const Color(0xFF334155) : AppColors.lightTextTertiary);
    final border = isDark
        ? (highContrast ? const Color(0xFF64748B) : AppColors.darkBorder)
        : (highContrast ? const Color(0xFF64748B) : AppColors.lightBorder);
    final borderStrong = isDark
        ? (highContrast ? const Color(0xFF94A3B8) : AppColors.darkBorderStrong)
        : (highContrast ? const Color(0xFF334155) : AppColors.lightBorderStrong);

    final palette = basePalette.copyWith(
      border: border,
      borderStrong: borderStrong,
      textTertiary: textTertiary,
    );

    final primary = isDark
        ? (highContrast ? AppColors.indigo200 : AppColors.indigo300)
        : (highContrast ? AppColors.indigo800 : AppColors.indigo600);
    final onPrimary = isDark ? const Color(0xFF050811) : AppColors.white;
    final primaryContainer = isDark
        ? (highContrast ? const Color(0xFF312E81) : const Color(0xFF252E5B))
        : (highContrast ? AppColors.indigo100 : AppColors.indigo50);
    final onPrimaryContainer = isDark
        ? (highContrast ? AppColors.white : AppColors.indigo100)
        : (highContrast ? const Color(0xFF1E1B4B) : AppColors.indigo800);

    final secondary = isDark
        ? (highContrast ? AppColors.blue200 : AppColors.blue300)
        : (highContrast ? AppColors.blue800 : AppColors.blue600);
    final onSecondary = isDark ? const Color(0xFF050811) : AppColors.white;
    final secondaryContainer = isDark
        ? (highContrast ? const Color(0xFF1E3A8A) : const Color(0xFF172D5C))
        : (highContrast ? AppColors.blue100 : AppColors.blue50);
    final onSecondaryContainer = isDark
        ? (highContrast ? AppColors.white : AppColors.blue100)
        : (highContrast ? const Color(0xFF172554) : AppColors.blue800);

    final borderWidth = highContrast ? 1.5 : 1.0;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      error: palette.danger.foreground,
      onError: isDark ? const Color(0xFF050811) : AppColors.white,
      errorContainer: palette.danger.background,
      onErrorContainer: palette.danger.foreground,
      outline: palette.borderStrong,
      outlineVariant: palette.border,
      surfaceContainerLowest: background,
      surfaceContainerLow: palette.surfaceMuted,
      surfaceContainer: surface,
      surfaceContainerHigh: isDark
          ? const Color(0xFF1E2B48)
          : AppColors.indigo50,
    );

    final textTheme = AppTypography.buildTextTheme(
      primary: textPrimary,
      secondary: textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: textTheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: textPrimary, size: 22),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: BorderSide(color: palette.border, width: borderWidth),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          side: BorderSide(color: palette.border, width: borderWidth),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: palette.borderStrong,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: textSecondary,
        textColor: textPrimary,
        minVerticalPadding: AppSpacing.xs + 2,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return onPrimary;
          return textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primary;
          return palette.surfaceMuted;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primary;
          return palette.borderStrong;
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: BorderSide(color: palette.borderStrong, width: borderWidth),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 450),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceMuted : AppColors.lightTextPrimary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        textStyle: textTheme.labelSmall?.copyWith(color: AppColors.white),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: borderWidth,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 3,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: palette.textTertiary),
        prefixIconColor: palette.textTertiary,
        suffixIconColor: palette.textTertiary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: palette.border, width: borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: palette.border, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: primary, width: highContrast ? 2.2 : 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(
            color: palette.danger.foreground,
            width: borderWidth,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(
            color: palette.danger.foreground,
            width: highContrast ? 2.2 : 1.6,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: primaryContainer,
        checkmarkColor: onPrimaryContainer,
        side: BorderSide(color: palette.border, width: borderWidth),
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: onPrimaryContainer,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs + 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: palette.border, width: borderWidth),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return primaryContainer;
            }
            return surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return onPrimaryContainer;
            }
            return textSecondary;
          }),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 3,
        highlightElevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        extendedTextStyle: textTheme.labelLarge?.copyWith(color: onPrimary),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: BorderSide(color: palette.border, width: borderWidth),
        ),
        textStyle: textTheme.bodyMedium?.copyWith(color: textPrimary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? AppColors.darkSurfaceMuted
            : AppColors.lightTextPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primaryContainer,
        elevation: 0,
        height: 70,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: primary, size: 24);
          }
          return IconThemeData(color: palette.textTertiary, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelSmall?.copyWith(
              color: primary,
              fontWeight: FontWeight.w700,
            );
          }
          return textTheme.labelSmall?.copyWith(
            color: palette.textTertiary,
            fontWeight: FontWeight.w500,
          );
        }),
      ),
    );
  }
}

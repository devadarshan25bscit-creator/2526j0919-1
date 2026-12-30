import 'package:flutter/material.dart';
import 'package:formly/core/theme/app_colors.dart';

/// Semantic color pair for accessible badges, alerts, and icon containers.
@immutable
class SemanticTone {
  const SemanticTone({
    required this.foreground,
    required this.background,
  });

  final Color foreground;
  final Color background;

  static SemanticTone lerp(SemanticTone a, SemanticTone b, double t) {
    return SemanticTone(
      foreground: Color.lerp(a.foreground, b.foreground, t) ?? a.foreground,
      background: Color.lerp(a.background, b.background, t) ?? a.background,
    );
  }
}

/// Custom [ThemeExtension] carrying Formly's design-system surface,
/// semantic tone, border, and gradient tokens.
@immutable
class FormlyPalette extends ThemeExtension<FormlyPalette> {
  const FormlyPalette({
    required this.surfaceMuted,
    required this.border,
    required this.borderStrong,
    required this.textTertiary,
    required this.brandGradient,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.neutral,
  });

  final Color surfaceMuted;
  final Color border;
  final Color borderStrong;
  final Color textTertiary;
  final LinearGradient brandGradient;
  final SemanticTone success;
  final SemanticTone warning;
  final SemanticTone danger;
  final SemanticTone info;
  final SemanticTone neutral;

  static const FormlyPalette light = FormlyPalette(
    surfaceMuted: AppColors.lightSurfaceMuted,
    border: AppColors.lightBorder,
    borderStrong: AppColors.lightBorderStrong,
    textTertiary: AppColors.lightTextTertiary,
    brandGradient: AppColors.brandGradientLight,
    success: SemanticTone(
      foreground: AppColors.successLightFg,
      background: AppColors.successLightBg,
    ),
    warning: SemanticTone(
      foreground: AppColors.warningLightFg,
      background: AppColors.warningLightBg,
    ),
    danger: SemanticTone(
      foreground: AppColors.dangerLightFg,
      background: AppColors.dangerLightBg,
    ),
    info: SemanticTone(
      foreground: AppColors.infoLightFg,
      background: AppColors.infoLightBg,
    ),
    neutral: SemanticTone(
      foreground: AppColors.neutralLightFg,
      background: AppColors.neutralLightBg,
    ),
  );

  static const FormlyPalette dark = FormlyPalette(
    surfaceMuted: AppColors.darkSurfaceMuted,
    border: AppColors.darkBorder,
    borderStrong: AppColors.darkBorderStrong,
    textTertiary: AppColors.darkTextTertiary,
    brandGradient: AppColors.brandGradientDark,
    success: SemanticTone(
      foreground: AppColors.successDarkFg,
      background: AppColors.successDarkBg,
    ),
    warning: SemanticTone(
      foreground: AppColors.warningDarkFg,
      background: AppColors.warningDarkBg,
    ),
    danger: SemanticTone(
      foreground: AppColors.dangerDarkFg,
      background: AppColors.dangerDarkBg,
    ),
    info: SemanticTone(
      foreground: AppColors.infoDarkFg,
      background: AppColors.infoDarkBg,
    ),
    neutral: SemanticTone(
      foreground: AppColors.neutralDarkFg,
      background: AppColors.neutralDarkBg,
    ),
  );

  static FormlyPalette of(BuildContext context) {
    return Theme.of(context).extension<FormlyPalette>() ?? light;
  }

  @override
  FormlyPalette copyWith({
    Color? surfaceMuted,
    Color? border,
    Color? borderStrong,
    Color? textTertiary,
    LinearGradient? brandGradient,
    SemanticTone? success,
    SemanticTone? warning,
    SemanticTone? danger,
    SemanticTone? info,
    SemanticTone? neutral,
  }) {
    return FormlyPalette(
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textTertiary: textTertiary ?? this.textTertiary,
      brandGradient: brandGradient ?? this.brandGradient,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      neutral: neutral ?? this.neutral,
    );
  }

  @override
  FormlyPalette lerp(covariant ThemeExtension<FormlyPalette>? other, double t) {
    if (other is! FormlyPalette) return this;
    return FormlyPalette(
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t) ??
          surfaceMuted,
      border: Color.lerp(border, other.border, t) ?? border,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t) ??
          borderStrong,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t) ??
          textTertiary,
      brandGradient: LinearGradient.lerp(brandGradient, other.brandGradient, t) ??
          brandGradient,
      success: SemanticTone.lerp(success, other.success, t),
      warning: SemanticTone.lerp(warning, other.warning, t),
      danger: SemanticTone.lerp(danger, other.danger, t),
      info: SemanticTone.lerp(info, other.info, t),
      neutral: SemanticTone.lerp(neutral, other.neutral, t),
    );
  }
}

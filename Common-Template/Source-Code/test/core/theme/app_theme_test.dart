import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/core/theme/app_theme.dart';
import 'package:formly/core/theme/formly_palette.dart';

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final brightest = math.max(l1, l2);
  final darkest = math.min(l1, l2);
  return (brightest + 0.05) / (darkest + 0.05);
}

void main() {
  group('AppTheme accessibility contrast (WCAG AA >= 4.5:1)', () {
    for (final entry in {
      'light': AppTheme.light,
      'dark': AppTheme.dark,
    }.entries) {
      test('${entry.key} theme meets contrast requirements', () {
        final theme = entry.value;
        final scheme = theme.colorScheme;
        final palette = theme.extension<FormlyPalette>()!;

        expect(
          _contrastRatio(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5),
          reason: 'onPrimary vs primary',
        );
        expect(
          _contrastRatio(scheme.onSecondary, scheme.secondary),
          greaterThanOrEqualTo(4.5),
          reason: 'onSecondary vs secondary',
        );
        expect(
          _contrastRatio(scheme.onSurface, scheme.surface),
          greaterThanOrEqualTo(4.5),
          reason: 'onSurface vs surface',
        );
        expect(
          _contrastRatio(scheme.onSurfaceVariant, scheme.surface),
          greaterThanOrEqualTo(4.5),
          reason: 'onSurfaceVariant vs surface',
        );
        expect(
          _contrastRatio(scheme.onPrimaryContainer, scheme.primaryContainer),
          greaterThanOrEqualTo(4.5),
          reason: 'onPrimaryContainer vs primaryContainer',
        );

        for (final toneEntry in {
          'success': palette.success,
          'warning': palette.warning,
          'danger': palette.danger,
          'info': palette.info,
          'neutral': palette.neutral,
        }.entries) {
          expect(
            _contrastRatio(
              toneEntry.value.foreground,
              toneEntry.value.background,
            ),
            greaterThanOrEqualTo(4.5),
            reason: '${toneEntry.key} badge foreground vs background',
          );
        }
      });
    }
  });
}

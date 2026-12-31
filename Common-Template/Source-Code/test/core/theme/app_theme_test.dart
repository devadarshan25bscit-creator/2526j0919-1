import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/core/theme/app_theme.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/core/utils/responsive_layout.dart';
import 'package:formly/features/settings/presentation/controllers/theme_controller.dart';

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
      'lightHighContrast': AppTheme.lightHighContrast,
      'darkHighContrast': AppTheme.darkHighContrast,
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
          _contrastRatio(palette.textTertiary, scheme.surface),
          greaterThanOrEqualTo(4.5),
          reason: 'textTertiary vs surface',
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

  test('ThemeController persists mode, text scale, and high contrast', () {
    final store = InMemoryLocalStore();
    final controller = ThemeController(localStore: store);

    controller.setThemeMode(ThemeMode.dark);
    controller.setTextScale(AppTextScale.extraLarge);
    controller.setHighContrast(true);

    final restored = ThemeController(localStore: store);
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.textScale, AppTextScale.extraLarge);
    expect(restored.highContrast, isTrue);
  });

  test('ResponsiveLayout adapts breakpoints, padding, and columns', () {
    expect(ResponsiveLayout.sizeForWidth(360), LayoutSize.compact);
    expect(ResponsiveLayout.sizeForWidth(720), LayoutSize.medium);
    expect(ResponsiveLayout.sizeForWidth(1024), LayoutSize.expanded);

    expect(
      ResponsiveLayout.horizontalPaddingForWidth(1024),
      greaterThan(ResponsiveLayout.horizontalPaddingForWidth(360)),
    );
    expect(ResponsiveLayout.gridColumnsForWidth(360), 2);
    expect(ResponsiveLayout.gridColumnsForWidth(720), 3);
    expect(ResponsiveLayout.gridColumnsForWidth(1024), 4);
  });

  testWidgets(
    'Settings screen supports text scaling and high contrast controls',
    (tester) async {
      final store = InMemoryLocalStore();
      await tester.pumpWidget(
        FormlyApp(
          localStore: store,
          initialRoute: AppRouter.settings,
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Text size'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Text size'), findsOneWidget);
      await tester.tap(find.text('XL'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('High contrast'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('High contrast'));
      await tester.pumpAndSettle();

      final persisted = ThemeController(localStore: store);
      expect(persisted.textScale, AppTextScale.extraLarge);
      expect(persisted.highContrast, isTrue);
    },
  );
}

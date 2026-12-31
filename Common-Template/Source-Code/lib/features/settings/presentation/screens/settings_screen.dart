import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/app_colors.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/settings/presentation/controllers/theme_controller.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/formly_logo.dart';

/// Application settings screen featuring theme selection, palette preview,
/// and app metadata.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final themeController = scope.themeController;
    final auth = scope.authController;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);

    return AppScaffold(
      title: 'Settings',
      body: ListenableBuilder(
        listenable: Listenable.merge([themeController, auth]),
        builder: (context, _) {
          final user = auth.currentUser;
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            children: [
              const AppSectionHeader(
                title: 'Account',
                subtitle: 'Manage your Formly session',
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        AppIconBadge(
                          icon: (user?.isGuest ?? true)
                              ? Icons.person_outline_rounded
                              : Icons.verified_user_rounded,
                          size: 42,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.displayName ?? 'Not signed in',
                                style: textTheme.titleSmall,
                              ),
                              Text(
                                user == null
                                    ? 'Sign in or explore as a guest'
                                    : (user.isGuest
                                          ? 'Guest session (local only)'
                                          : (user.email ?? '')),
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: user == null
                          ? 'Sign In or Register'
                          : (user.isGuest ? 'Switch to Account' : 'Sign Out'),
                      icon: user == null
                          ? Icons.login_rounded
                          : Icons.logout_rounded,
                      variant: AppButtonVariant.secondary,
                      expand: true,
                      onPressed: () {
                        auth.signOut();
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRouter.auth,
                          (_) => false,
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const AppSectionHeader(
                title: 'Appearance',
                subtitle: 'Theme, text size, and high-contrast accessibility',
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AppIconBadge(
                          icon: Icons.palette_outlined,
                          size: 38,
                          iconSize: 18,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text('Theme mode', style: textTheme.titleSmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('System'),
                            icon: Icon(Icons.brightness_auto_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Light'),
                            icon: Icon(Icons.light_mode_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                            icon: Icon(Icons.dark_mode_outlined),
                          ),
                        ],
                        selected: {themeController.themeMode},
                        onSelectionChanged: (selection) {
                          themeController.setThemeMode(selection.first);
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Divider(color: palette.border, height: 1),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        const AppIconBadge(
                          icon: Icons.text_fields_rounded,
                          size: 38,
                          iconSize: 18,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Text size', style: textTheme.titleSmall),
                              Text(
                                'Scale Formly text comfortably',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<AppTextScale>(
                        segments: [
                          for (final scale in AppTextScale.values)
                            ButtonSegment(
                              value: scale,
                              label: Text(scale.label),
                            ),
                        ],
                        selected: {themeController.textScale},
                        onSelectionChanged: (selection) {
                          themeController.setTextScale(selection.first);
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('High contrast'),
                      subtitle: const Text(
                        'Stronger borders, focus rings & text contrast',
                      ),
                      value: themeController.highContrast,
                      onChanged: themeController.setHighContrast,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const AppSectionHeader(
                title: 'Design System',
                subtitle: 'Accessible blue, white, and indigo color tokens',
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _ColorSwatchChip(
                      label: 'Indigo',
                      color: colorScheme.primary,
                    ),
                    _ColorSwatchChip(
                      label: 'Blue',
                      color: colorScheme.secondary,
                    ),
                    _ColorSwatchChip(
                      label: 'Success',
                      color: palette.success.foreground,
                    ),
                    _ColorSwatchChip(
                      label: 'Warning',
                      color: palette.warning.foreground,
                    ),
                    _ColorSwatchChip(
                      label: 'Danger',
                      color: palette.danger.foreground,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const AppSectionHeader(
                title: 'Brand Identity',
                subtitle: 'Consistent Formly mark across light, dark & brand surfaces',
              ),
              const SizedBox(height: AppSpacing.sm),
              const AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _LogoPreviewTile(
                      label: 'Primary',
                      backgroundColor: AppColors.lightSurfaceMuted,
                      variant: FormlyLogoVariant.branded,
                    ),
                    _LogoPreviewTile(
                      label: 'On Brand',
                      backgroundColor: AppColors.indigo700,
                      variant: FormlyLogoVariant.light,
                    ),
                    _LogoPreviewTile(
                      label: 'Dark',
                      backgroundColor: AppColors.darkBackground,
                      variant: FormlyLogoVariant.dark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const AppSectionHeader(title: 'About'),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FormlyWordmark(
                      logoSize: 48,
                      showShadow: true,
                      subtitle: 'Version ${AppConstants.appVersion}',
                      subtitleColor: colorScheme.primary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      AppConstants.appTagline,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Reminders & Notifications',
                      icon: Icons.notifications_outlined,
                      variant: AppButtonVariant.secondary,
                      expand: true,
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRouter.reminders);
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppButton(
                      label: 'Replay Intro Tour',
                      icon: Icons.explore_outlined,
                      variant: AppButtonVariant.tonal,
                      expand: true,
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRouter.onboarding);
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LogoPreviewTile extends StatelessWidget {
  const _LogoPreviewTile({
    required this.label,
    required this.backgroundColor,
    required this.variant,
  });

  final String label;
  final Color backgroundColor;
  final FormlyLogoVariant variant;

  @override
  Widget build(BuildContext context) {
    final palette = FormlyPalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: palette.border),
          ),
          child: FormlyLogoMark(
            size: 42,
            variant: variant,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}

class _ColorSwatchChip extends StatelessWidget {
  const _ColorSwatchChip({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = FormlyPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

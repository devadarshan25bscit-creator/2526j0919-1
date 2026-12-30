import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/forms/presentation/widgets/summary_stat_tile.dart';
import 'package:formly/features/navigation/presentation/controllers/navigation_controller.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';

/// Profile tab combining user/guest info, live Formly stats, theme switch,
/// and navigation shortcuts.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final auth = scope.authController;
    final dashboard = scope.dashboardController;
    final forms = scope.formsController;
    final quiz = scope.quizController;
    final themeController = scope.themeController;
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);

    return AppScaffold(
      title: 'Profile',
      body: ListenableBuilder(
        listenable: Listenable.merge([
          auth,
          dashboard,
          forms,
          quiz,
          themeController,
        ]),
        builder: (context, _) {
          final user = auth.currentUser;
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            children: [
              AppCard(
                variant: AppCardVariant.gradient,
                borderRadius: AppSpacing.radiusXl,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            (user?.firstName ?? 'G')[0].toUpperCase(),
                            style: textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.displayName ?? 'Guest Explorer',
                                style: textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                user == null
                                    ? 'Sign in to personalize Formly'
                                    : (user.isGuest
                                          ? 'Guest session (local only)'
                                          : (user.email ?? '')),
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: SummaryStatTile(
                            label: 'Saved',
                            value: '${dashboard.savedCount}',
                            icon: Icons.bookmark_outline_rounded,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs + 2),
                        Expanded(
                          child: SummaryStatTile(
                            label: 'Forms',
                            value: '${forms.allItems.length}',
                            icon: Icons.description_outlined,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs + 2),
                        Expanded(
                          child: SummaryStatTile(
                            label: 'Best Quiz',
                            value: '${quiz.bestScore}/${quiz.questions.length}',
                            icon: Icons.emoji_events_outlined,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const AppSectionHeader(title: 'Preferences'),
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
                    const SizedBox(height: AppSpacing.sm),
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
                        onSelectionChanged: (selection) =>
                            themeController.setThemeMode(selection.first),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const AppSectionHeader(title: 'Shortcuts'),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ProfileActionRow(
                      icon: Icons.folder_outlined,
                      title: 'My Forms',
                      subtitle: 'Manage and edit your saved forms',
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRouter.forms),
                    ),
                    Divider(color: palette.border),
                    _ProfileActionRow(
                      icon: Icons.notifications_outlined,
                      title: 'Reminders & Notifications',
                      subtitle:
                          '${scope.remindersController.upcomingCount} upcoming • optional alerts',
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRouter.reminders),
                    ),
                    Divider(color: palette.border),
                    _ProfileActionRow(
                      icon: Icons.settings_outlined,
                      title: 'Settings & Design System',
                      subtitle: 'Palette, branding, and app info',
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRouter.settings),
                    ),
                    Divider(color: palette.border),
                    _ProfileActionRow(
                      icon: Icons.explore_outlined,
                      title: 'Replay Intro Tour',
                      subtitle: 'Revisit Formly onboarding slides',
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRouter.onboarding),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: user == null
                    ? 'Sign In or Register'
                    : (user.isGuest ? 'Switch to Account' : 'Sign Out'),
                icon: user == null ? Icons.login_rounded : Icons.logout_rounded,
                variant: AppButtonVariant.secondary,
                expand: true,
                onPressed: () {
                  auth.signOut();
                  scope.navigationController.selectTab(AppTab.home);
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRouter.auth,
                    (_) => false,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileActionRow extends StatelessWidget {
  const _ProfileActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            AppIconBadge(
              icon: icon,
              size: 38,
              iconSize: 18,
              borderRadius: AppSpacing.radiusSm,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: palette.textTertiary),
          ],
        ),
      ),
    );
  }
}

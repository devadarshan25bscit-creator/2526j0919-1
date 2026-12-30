import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/auth/presentation/screens/auth_screen.dart';
import 'package:formly/features/auth/presentation/widgets/auth_header.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_text_field.dart';

/// Dedicated, welcoming Guest Access screen allowing users to explore Formly
/// immediately without creating an account.
class GuestAccessScreen extends StatefulWidget {
  const GuestAccessScreen({super.key});

  @override
  State<GuestAccessScreen> createState() => _GuestAccessScreenState();
}

class _GuestAccessScreenState extends State<GuestAccessScreen> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _enterAsGuest() async {
    final auth = AppScope.of(context).authController;
    final ok = await auth.continueAsGuest(displayName: _nameController.text);
    if (ok && mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRouter.home,
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context).authController;
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);

    return AppScaffold(
      title: 'Guest Access',
      body: ListenableBuilder(
        listenable: auth,
        builder: (context, _) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                children: [
                  const AuthHeader(
                    title: 'Explore Formly freely',
                    subtitle:
                        'Preview forms, test workflows, and experience the workspace with zero commitment.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          label: 'Display name (optional)',
                          hintText: 'How should we greet you?',
                          helperText: 'Defaults to "Guest" if left blank',
                          controller: _nameController,
                          prefixIcon: const Icon(Icons.badge_outlined),
                          textInputAction: TextInputAction.done,
                          enabled: !auth.isLoading,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Included in Guest Mode',
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const _GuestBenefitRow(
                          icon: Icons.dashboard_outlined,
                          title: 'Full workspace preview',
                          subtitle: 'Browse, search, filter, and create forms.',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const _GuestBenefitRow(
                          icon: Icons.lock_open_rounded,
                          title: 'No account needed',
                          subtitle: 'Jump straight in with zero sign-up steps.',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const _GuestBenefitRow(
                          icon: Icons.upgrade_rounded,
                          title: 'Upgrade anytime',
                          subtitle: 'Switch to a full account from Settings.',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: palette.info.background,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: palette.info.foreground,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  'Guest sessions stay local to this visit and are not synced to the cloud.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: palette.info.foreground,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppButton(
                          label: 'Enter Workspace',
                          icon: Icons.arrow_forward_rounded,
                          isLoading: auth.isLoading,
                          expand: true,
                          onPressed: _enterAsGuest,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          label: 'Create Free Account',
                          variant: AppButtonVariant.secondary,
                          expand: true,
                          onPressed: auth.isLoading
                              ? null
                              : () {
                                  Navigator.of(context).pushReplacementNamed(
                                    AppRouter.auth,
                                    arguments: AuthMode.register,
                                  );
                                },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GuestBenefitRow extends StatelessWidget {
  const _GuestBenefitRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIconBadge(
          icon: icon,
          size: 36,
          iconSize: 18,
          borderRadius: AppSpacing.radiusSm,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.labelLarge),
              Text(subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

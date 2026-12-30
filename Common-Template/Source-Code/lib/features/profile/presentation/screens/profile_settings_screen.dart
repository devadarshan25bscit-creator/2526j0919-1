import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/features/navigation/presentation/controllers/navigation_controller.dart';
import 'package:formly/features/profile/domain/profile_preferences.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_icon_badge.dart';
import 'package:formly/shared/widgets/app_scaffold.dart';
import 'package:formly/shared/widgets/app_section_header.dart';
import 'package:formly/shared/widgets/app_text_field.dart';

/// Complete profile management screen covering editable personal details,
/// language preferences, theme selection, notification toggles, and logout.
class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final scope = AppScope.of(context);
      final user = scope.authController.currentUser;
      final profile = scope.profileController;
      _nameController.text = profile.resolveDisplayName(user);
      _emailController.text = profile.resolveEmail(user);
      _phoneController.text = profile.details.phone;
      _bioController.text = profile.details.bio;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final scope = AppScope.of(context);
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();

    scope.profileController.saveDetails(
      displayName: name,
      email: email,
      phone: _phoneController.text.trim(),
      bio: _bioController.text.trim(),
    );
    scope.authController.updateProfile(displayName: name, email: email);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Profile details saved.'),
        ),
      );
  }

  Future<void> _showLanguageSheet() async {
    final profile = AppScope.of(context).profileController;
    final selected = await showModalBottomSheet<AppLanguage>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose language',
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Guide translations roll out progressively as verified.',
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final lang in AppLanguage.values)
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    title: Text(lang.nativeLabel),
                    subtitle: Text(lang.label),
                    trailing: profile.language == lang
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: Theme.of(sheetContext).colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(lang),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null && mounted) {
      profile.setLanguage(selected);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Language preference set to ${selected.label}.'),
          ),
        );
    }
  }

  Future<void> _confirmLogout() async {
    final scope = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log out of Formly?'),
          content: const Text(
            'Your saved guides, checklists, quiz history, and preferences stay safely stored on this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      scope.authController.signOut();
      scope.navigationController.selectTab(AppTab.home);
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRouter.auth,
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final auth = scope.authController;
    final profile = scope.profileController;
    final themeController = scope.themeController;
    final reminders = scope.remindersController;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = FormlyPalette.of(context);

    return AppScaffold(
      title: 'Profile Management',
      body: ListenableBuilder(
        listenable: Listenable.merge([
          auth,
          profile,
          themeController,
          reminders,
        ]),
        builder: (context, _) {
          final user = auth.currentUser;
          final prefs = reminders.preferences;

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            children: [
              // 1. Editable Personal Details
              const AppSectionHeader(
                title: 'Personal details',
                subtitle: 'Keep your profile information up to date',
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _nameController,
                        label: 'Full name',
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        validator: (value) {
                          if (value == null || value.trim().length < 2) {
                            return 'Enter at least 2 characters.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        controller: _emailController,
                        label: 'Email address',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email_outlined),
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) return null;
                          if (!trimmed.contains('@') || !trimmed.contains('.')) {
                            return 'Enter a valid email address.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        controller: _phoneController,
                        label: 'Phone (optional)',
                        keyboardType: TextInputType.phone,
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        controller: _bioController,
                        label: 'Short note / goal (optional)',
                        hintText: 'e.g. Renewing passport & preparing KYC',
                        maxLines: 2,
                        prefixIcon: const Icon(Icons.flag_outlined),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: 'Save Changes',
                        icon: Icons.check_rounded,
                        expand: true,
                        onPressed: _saveProfile,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. Language Preferences
              const AppSectionHeader(
                title: 'Language preferences',
                subtitle: 'Choose your preferred reading language',
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  onTap: _showLanguageSheet,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        AppIconBadge(
                          icon: Icons.translate_rounded,
                          color: palette.info.foreground,
                          backgroundColor: palette.info.background,
                          size: 38,
                          iconSize: 18,
                          borderRadius: AppSpacing.radiusSm,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('App language', style: textTheme.titleSmall),
                              Text(
                                '${profile.language.nativeLabel} (${profile.language.label})',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Change',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3. Theme Selection
              const AppSectionHeader(
                title: 'Theme selection',
                subtitle: 'Personalize Formly appearance',
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: SizedBox(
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
              ),
              const SizedBox(height: AppSpacing.lg),

              // 4. Notification Settings
              AppSectionHeader(
                title: 'Notification settings',
                subtitle: 'Optional alerts persisted locally',
                trailing: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRouter.reminders),
                  child: const Text('All reminders'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Reminders & alerts'),
                      subtitle: const Text('Master toggle for all notifications'),
                      value: prefs.remindersEnabled,
                      onChanged: (value) => reminders.updatePreferences(
                        prefs.copyWith(remindersEnabled: value),
                      ),
                    ),
                    Divider(color: palette.border, height: 1),
                    SwitchListTile(
                      title: const Text('Deadline alerts'),
                      subtitle: const Text('Upcoming application cutoffs'),
                      value: prefs.remindersEnabled && prefs.deadlineAlerts,
                      onChanged: prefs.remindersEnabled
                          ? (value) => reminders.updatePreferences(
                              prefs.copyWith(deadlineAlerts: value),
                            )
                          : null,
                    ),
                    Divider(color: palette.border, height: 1),
                    SwitchListTile(
                      title: const Text('Checklist alerts'),
                      subtitle: const Text('Incomplete document reminders'),
                      value: prefs.remindersEnabled && prefs.checklistAlerts,
                      onChanged: prefs.remindersEnabled
                          ? (value) => reminders.updatePreferences(
                              prefs.copyWith(checklistAlerts: value),
                            )
                          : null,
                    ),
                    Divider(color: palette.border, height: 1),
                    SwitchListTile(
                      title: const Text('Saved task alerts'),
                      subtitle: const Text('Follow-ups on bookmarked guides'),
                      value: prefs.remindersEnabled && prefs.savedTaskAlerts,
                      onChanged: prefs.remindersEnabled
                          ? (value) => reminders.updatePreferences(
                              prefs.copyWith(savedTaskAlerts: value),
                            )
                          : null,
                    ),
                    Divider(color: palette.border, height: 1),
                    SwitchListTile(
                      title: const Text('Quiet hours'),
                      subtitle: const Text('Pause alerts overnight'),
                      value: prefs.remindersEnabled && prefs.quietHoursEnabled,
                      onChanged: prefs.remindersEnabled
                          ? (value) => reminders.updatePreferences(
                              prefs.copyWith(quietHoursEnabled: value),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 5. Account & Logout
              const AppSectionHeader(title: 'Account'),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: user == null ? 'Sign In or Register' : 'Log Out',
                icon: user == null ? Icons.login_rounded : Icons.logout_rounded,
                variant: AppButtonVariant.secondary,
                expand: true,
                onPressed: user == null
                    ? () => Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRouter.auth,
                        (_) => false,
                      )
                    : _confirmLogout,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          );
        },
      ),
    );
  }
}

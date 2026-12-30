import 'package:flutter/material.dart';
import 'package:formly/app/app_scope.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/formly_palette.dart';
import 'package:formly/core/utils/validators.dart';
import 'package:formly/features/auth/data/auth_repository.dart';
import 'package:formly/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:formly/features/auth/presentation/widgets/auth_header.dart';
import 'package:formly/features/auth/presentation/widgets/password_field.dart';
import 'package:formly/shared/widgets/app_button.dart';
import 'package:formly/shared/widgets/app_card.dart';
import 'package:formly/shared/widgets/app_text_field.dart';

/// Authentication tab modes supported by [AuthScreen].
enum AuthMode { login, register }

/// Unified Sign In and Create Account screen with smooth mode transitions,
/// validation, password visibility toggles, error banner, and Guest Access CTA.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    this.initialMode = AuthMode.login,
  });

  final AuthMode initialMode;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _registerFormKey = GlobalKey<FormState>();

  final TextEditingController _loginEmailController = TextEditingController();
  final TextEditingController _loginPasswordController =
      TextEditingController();

  final TextEditingController _registerNameController = TextEditingController();
  final TextEditingController _registerEmailController =
      TextEditingController();
  final TextEditingController _registerPasswordController =
      TextEditingController();
  final TextEditingController _registerConfirmController =
      TextEditingController();

  late AuthMode _mode;

  bool get _isLogin => _mode == AuthMode.login;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmController.dispose();
    super.dispose();
  }

  void _switchMode(AuthMode mode) {
    if (_mode == mode) return;
    AppScope.of(context).authController.clearError();
    setState(() => _mode = mode);
  }

  Future<void> _submitLogin() async {
    if (!(_loginFormKey.currentState?.validate() ?? false)) return;
    final auth = AppScope.of(context).authController;
    final ok = await auth.signIn(
      email: _loginEmailController.text,
      password: _loginPasswordController.text,
    );
    if (ok && mounted) {
      Navigator.of(context).pushReplacementNamed(AppRouter.home);
    }
  }

  Future<void> _submitRegister() async {
    if (!(_registerFormKey.currentState?.validate() ?? false)) return;
    final auth = AppScope.of(context).authController;
    final ok = await auth.register(
      displayName: _registerNameController.text,
      email: _registerEmailController.text,
      password: _registerPasswordController.text,
    );
    if (ok && mounted) {
      Navigator.of(context).pushReplacementNamed(AppRouter.home);
    }
  }

  void _fillDemoCredentials() {
    setState(() {
      _mode = AuthMode.login;
      _loginEmailController.text = InMemoryAuthRepository.demoEmail;
      _loginPasswordController.text = InMemoryAuthRepository.demoPassword;
    });
    AppScope.of(context).authController.clearError();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context).authController;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = FormlyPalette.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListenableBuilder(
              listenable: auth,
              builder: (context, _) {
                return ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.md,
                  ),
                  children: [
                    AuthHeader(
                      title: _isLogin ? 'Welcome back' : 'Create your account',
                      subtitle: _isLogin
                          ? 'Sign in to access your Formly workspace.'
                          : 'Set up your free Formly account in seconds.',
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Segmented tab switcher.
                    AppCard(
                      variant: AppCardVariant.tonal,
                      padding: const EdgeInsets.all(4),
                      borderRadius: AppSpacing.radiusMd,
                      child: Row(
                        children: [
                          Expanded(
                            child: _ModeTabButton(
                              label: 'Sign In',
                              selected: _isLogin,
                              onTap: () => _switchMode(AuthMode.login),
                            ),
                          ),
                          Expanded(
                            child: _ModeTabButton(
                              label: 'Create Account',
                              selected: !_isLogin,
                              onTap: () => _switchMode(AuthMode.register),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Main auth card with smooth animated switch between forms.
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            child: auth.errorMessage == null
                                ? const SizedBox.shrink()
                                : Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.md,
                                    ),
                                    child: AuthErrorBanner(
                                      message: auth.errorMessage!,
                                      onDismiss: auth.clearError,
                                    ),
                                  ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animation) {
                              final slide = Tween<Offset>(
                                begin: const Offset(0, 0.06),
                                end: Offset.zero,
                              ).animate(animation);
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: slide,
                                  child: child,
                                ),
                              );
                            },
                            child: _isLogin
                                ? _buildLoginForm(auth.isLoading)
                                : _buildRegisterForm(auth.isLoading),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Divider + Guest Access card.
                    Row(
                      children: [
                        Expanded(child: Divider(color: palette.border)),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                          child: Text(
                            'OR',
                            style: textTheme.labelSmall?.copyWith(
                              color: palette.textTertiary,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: palette.border)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Continue as Guest',
                      icon: Icons.person_outline_rounded,
                      variant: AppButtonVariant.tonal,
                      expand: true,
                      onPressed: auth.isLoading
                          ? null
                          : () {
                              auth.clearError();
                              Navigator.of(context).pushNamed(
                                AppRouter.guestAccess,
                              );
                            },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: Text(
                        AppConstants.appTrustBadge,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm(bool isLoading) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _loginFormKey,
      child: AutofillGroup(
        child: Column(
          key: const ValueKey('login_form'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Email address',
              hintText: 'you@example.com',
              controller: _loginEmailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              prefixIcon: const Icon(Icons.email_outlined),
              validator: Validators.email,
              enabled: !isLoading,
            ),
            const SizedBox(height: AppSpacing.md),
            PasswordField(
              label: 'Password',
              controller: _loginPasswordController,
              enabled: !isLoading,
              validator: (value) =>
                  Validators.minLength(value, 6, fieldName: 'Password'),
            ),
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: isLoading ? null : _fillDemoCredentials,
                child: Text(
                  'Use demo account',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: 'Sign In',
              icon: Icons.login_rounded,
              isLoading: isLoading,
              expand: true,
              onPressed: _submitLogin,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'New to Formly?',
                  style: textTheme.bodySmall,
                ),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => _switchMode(AuthMode.register),
                  child: const Text('Create an account'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterForm(bool isLoading) {
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _registerFormKey,
      child: AutofillGroup(
        child: Column(
          key: const ValueKey('register_form'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Full name',
              hintText: 'Alex Morgan',
              controller: _registerNameController,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              prefixIcon: const Icon(Icons.person_outline_rounded),
              validator: (value) =>
                  Validators.minLength(value, 2, fieldName: 'Full name'),
              enabled: !isLoading,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Email address',
              hintText: 'you@example.com',
              controller: _registerEmailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              prefixIcon: const Icon(Icons.email_outlined),
              validator: Validators.email,
              enabled: !isLoading,
            ),
            const SizedBox(height: AppSpacing.md),
            PasswordField(
              label: 'Password',
              hintText: 'Create a strong password',
              helperText: 'At least 8 characters with a letter and a number',
              controller: _registerPasswordController,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              validator: Validators.strongPassword,
              enabled: !isLoading,
            ),
            const SizedBox(height: AppSpacing.md),
            PasswordField(
              label: 'Confirm password',
              hintText: 'Re-enter your password',
              controller: _registerConfirmController,
              autofillHints: const [AutofillHints.newPassword],
              validator: (value) => Validators.confirmPassword(
                value,
                _registerPasswordController.text,
              ),
              enabled: !isLoading,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Create Account',
              icon: Icons.person_add_alt_1_rounded,
              isLoading: isLoading,
              expand: true,
              onPressed: _submitRegister,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Already have an account?',
                  style: textTheme.bodySmall,
                ),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => _switchMode(AuthMode.login),
                  child: const Text('Sign in'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected ? colorScheme.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Center(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/core/constants/app_spacing.dart';
import 'package:formly/core/theme/app_colors.dart';
import 'package:formly/shared/widgets/formly_logo.dart';

/// Modern branded splash screen with subtle motion, concentric ambient rings,
/// Formly's vector logo mark, and smooth transition to the main workspace.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.duration = AppConstants.splashDuration,
    this.autoNavigate = true,
  });

  final Duration duration;
  final bool autoNavigate;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _logoScale = Tween<double>(begin: 0.82, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.48, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.35, curve: Curves.easeOut),
      ),
    );
    _textFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.24, 0.65, curve: Curves.easeOut),
      ),
    );
    _textSlide =
        Tween<Offset>(
          begin: const Offset(0, 0.18),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.24, 0.65, curve: Curves.easeOutCubic),
          ),
        );
    _progress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.18, 0.96, curve: Curves.easeInOutCubic),
      ),
    );

    _controller.addStatusListener(_handleStatusChanged);
    _controller.forward();
  }

  void _handleStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && widget.autoNavigate && mounted) {
      Navigator.of(context).pushReplacementNamed(AppRouter.onboarding);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleStatusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.indigo800,
                AppColors.indigo600,
                AppColors.blue600,
              ],
            ),
          ),
          child: Stack(
            children: [
              // Subtle concentric ambient rings for depth and trust.
              const Positioned(
                top: -90,
                right: -70,
                child: _AmbientRing(size: 280, opacity: 0.08),
              ),
              const Positioned(
                bottom: -110,
                left: -90,
                child: _AmbientRing(size: 320, opacity: 0.07),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xl,
                  ),
                  child: Column(
                    children: [
                      const Spacer(),
                      // Animated hero logo mark.
                      FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.sm + 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(34),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: const FormlyLogoMark(
                              size: 88,
                              variant: FormlyLogoVariant.light,
                              showShadow: true,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      // Wordmark + calm trustworthy tagline.
                      FadeTransition(
                        opacity: _textFade,
                        child: SlideTransition(
                          position: _textSlide,
                          child: Column(
                            children: [
                              Text(
                                AppConstants.appName,
                                style: textTheme.displaySmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.0,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                AppConstants.appTagline,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Minimal bottom progress indicator & trust badge.
                      FadeTransition(
                        opacity: _textFade,
                        child: Column(
                          children: [
                            SizedBox(
                              width: 140,
                              child: AnimatedBuilder(
                                animation: _progress,
                                builder: (context, _) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                    child: LinearProgressIndicator(
                                      value: _progress.value,
                                      minHeight: 4,
                                      backgroundColor: Colors.white.withValues(
                                        alpha: 0.2,
                                      ),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xxs + 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.18),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified_user_rounded,
                                    size: 14,
                                    color: Color(0xFFBAE6FD),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    AppConstants.appTrustBadge,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.92,
                                      ),
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'v${AppConstants.appVersion}',
                              style: textTheme.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmbientRing extends StatelessWidget {
  const _AmbientRing({
    required this.size,
    required this.opacity,
  });

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: opacity),
            width: 34,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../core/config/app_brand.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'widgets/buynaija_logo.dart';
import '../application/auth_providers.dart';
import 'widgets/splash_badge_row.dart';

/// Animated Splash Screen communicating the MLM Merchant Marketplace.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.9, curve: Curves.easeIn),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) _navigateToNext();
        });
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToNext() {
    if (!mounted) return;
    final auth = ref.read(authStateProvider);
    if (auth.isAuthenticated) {
      if (auth.isMerchant) {
        context.go('/merchant');
      } else {
        context.go('/home');
      }
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const [Color(0xFF0F1A12), Color(0xFF172A1D)]
                : const [Color(0xFF172A1D), Color(0xFF26402E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // Animated Wordmark Signature (Brand Identity Guide P.01)
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: const NaijahandsLogo(
                    fontSize: 52,
                    forceDarkBackground: true,
                  ),
                ),

                const SizedBox(height: AppSpacing.xl),

                // Animated Titles & Brand Tagline
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      children: [
                        Text(
                          AppBrand.tagline,
                          style: AppTypography.editorialItalic.copyWith(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        // const SizedBox(height: AppSpacing.sm),
                        // Container(
                        //   padding: const EdgeInsets.symmetric(
                        //     horizontal: AppSpacing.sm,
                        //     vertical: 4,
                        //   ),
                        //   decoration: BoxDecoration(
                        //     color: AppColors.secondary.withAlpha(30),
                        //     borderRadius: AppSpacing.borderRadiusSM,
                        //   ),
                        //   child: Text(
                        //     'COMMERCE · MANUFACTURERS · NETWORK EARNINGS',
                        //     style: AppTypography.caption.copyWith(
                        //       color: AppColors.secondary,
                        //       fontWeight: FontWeight.w800,
                        //       letterSpacing: 0.8,
                        //       fontSize: 10,
                        //     ),
                        //   ),
                        // ),
                        // const SizedBox(height: AppSpacing.md),
                        // Text(
                        //   '${AppBrand.subTagline} Shop from trusted local vendors and grow with our community.',
                        //   style: AppTypography.bodySmall.copyWith(
                        //     color: Colors.white.withAlpha(200),
                        //     height: 1.5,
                        //   ),
                        //   textAlign: TextAlign.center,
                        // ),
                      ],
                    ),
                  ),
                ),

                // const SizedBox(height: AppSpacing.xxl),

                // Value highlights
                // FadeTransition(
                //   opacity: _fadeAnimation,
                //   child: const SplashBadgeRow(),
                // ),
                const Spacer(),

                // Get Started action button
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _navigateToNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: AppColors.primary,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppSpacing.avatarRadius,
                        ),
                        elevation: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            ref.watch(isAuthenticatedProvider)
                                ? 'Continue to App'
                                : 'Get Started',
                            style: AppTypography.buttonLarge.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedArrowRight01,
                            color: AppColors.primary,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

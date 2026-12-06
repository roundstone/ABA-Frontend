import 'dart:math';

import 'package:app/core/config/app_brand.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../core/router/router_redirect.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/widgets/app_button.dart';
import '../application/auth_providers.dart';
import '../domain/auth_entities.dart';
import '../domain/customer_registration_validator.dart';
import 'widgets/auth_error_banner.dart';
import 'widgets/customer_register_fields.dart';

class CustomerRegisterScreen extends ConsumerStatefulWidget {
  const CustomerRegisterScreen({super.key});

  @override
  ConsumerState<CustomerRegisterScreen> createState() =>
      _CustomerRegisterScreenState();
}

class _CustomerRegisterScreenState
    extends ConsumerState<CustomerRegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _referralController = TextEditingController();
  bool _acceptTerms = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Debug: pre-fill with registration credentials
    if (kDebugMode) {
      _nameController.text = 'David Osagie Enabulele';
      final random = DateTime.now().millisecondsSinceEpoch;
      _emailController.text = 'david$random@gmail.com';
      _usernameController.text = 'david$random';
      final randomPhone = Random().nextInt(99999999);
      _phoneController.text = '081$randomPhone';
      _passwordController.text = 'password123';
      _confirmPasswordController.text = 'password123';
      _referralController.text = '';
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _nameController,
      _emailController,
      _usernameController,
      _phoneController,
      _passwordController,
      _confirmPasswordController,
      _referralController,
    ]) {
      controller.dispose();
    }

    super.dispose();
  }

  String? get _redirectTarget {
    try {
      return GoRouterState.of(context).uri.queryParameters['redirect'];
    } catch (_) {
      return null;
    }
  }

  String get _loginRoute {
    final redirect = _redirectTarget;
    if (redirect != null && redirect.isNotEmpty) {
      return '/login?redirect=${Uri.encodeComponent(redirect)}';
    }
    return '/login';
  }

  Future<void> _showErrorsDialog(List<String> errors) async {
    if (!mounted || errors.isEmpty) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: AppColors.error),
            SizedBox(width: AppSpacing.sm),
            Expanded(child: Text('Please fix these issues')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: errors
                .map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                        Expanded(child: Text(e, style: AppTypography.bodySmall)),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    ref.read(authStateProvider.notifier).clearError();
    _formKey.currentState?.validate();

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final username = _usernameController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    final referralCode = _referralController.text.trim();

    final validationErrors = CustomerRegistrationValidator.validateAll(
      name: name,
      username: username,
      email: email,
      phone: phone,
      password: password,
      confirmPassword: confirmPassword,
      acceptTerms: _acceptTerms,
    );

    if (validationErrors.isNotEmpty) {
      await _showErrorsDialog(validationErrors);
      return;
    }

    final success = await ref
        .read(authStateProvider.notifier)
        .registerCustomer(
          CustomerRegistrationParams(
            fullName: name,
            email: email,
            username: username,
            phone: phone,
            password: password,
            confirmPassword: confirmPassword,
            referralCode: referralCode.isEmpty ? null : referralCode,
          ),
        );

    if (!mounted) return;
    if (success) {
      final redirect = _redirectTarget;
      if (isSafePostAuthRedirect(redirect, isMerchant: false)) {
        context.go(redirect!);
      } else {
        context.go('/home');
      }
      return;
    }

    final serverError = ref.read(authStateProvider).errorMessage;
    if (serverError != null && serverError.isNotEmpty) {
      final lines = serverError
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      await _showErrorsDialog(lines);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedArrowLeft01,
            color: isDark ? Colors.white : AppColors.onBackground,
            size: 20,
          ),
          onPressed: () => context.go(_loginRoute),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Create Customer Account',
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),

              Text(
                'Join the ${AppBrand.name} community. Shop, refer friends, and earn commissions.',
                style: AppTypography.bodySmall.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              if (authState.errorMessage != null)
                AuthErrorBanner(
                  title: 'Registration failed',
                  message: authState.errorMessage!,
                  onDismiss: () =>
                      ref.read(authStateProvider.notifier).clearError(),
                ),
              Form(
                key: _formKey,
                child: CustomerRegisterFields(
                  nameController: _nameController,
                  emailController: _emailController,
                  phoneController: _phoneController,
                  usernameController: _usernameController,
                  passwordController: _passwordController,
                  confirmPasswordController: _confirmPasswordController,
                  referralController: _referralController,
                  obscurePassword: _obscurePassword,
                  onToggleObscurePassword: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  obscureConfirmPassword: _obscureConfirmPassword,
                  onToggleObscureConfirmPassword: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
              ),
              CheckboxListTile(
                value: _acceptTerms,
                onChanged: (v) => setState(() => _acceptTerms = v ?? false),
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                title: Text.rich(
                  TextSpan(
                    style: AppTypography.caption,
                    children: [
                      const TextSpan(text: 'I agree to the '),
                      TextSpan(
                        text: 'Terms of Service',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => ExternalLinks.openUrl(
                                context,
                                ExternalLinks.termsUrl,
                              ),
                      ),
                      const TextSpan(text: ' & '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => ExternalLinks.openUrl(
                                context,
                                ExternalLinks.privacyUrl,
                              ),
                      ),
                    ],
                  ),
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton.primary(
                label: 'Create Account',
                isLoading: authState.isLoading,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.grey,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go(_loginRoute),
                    child: Text(
                      'Log in',
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

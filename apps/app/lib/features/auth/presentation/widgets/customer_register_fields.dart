import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/customer_registration_validator.dart';
import 'referral_signup_field.dart';

class CustomerRegisterFields extends StatefulWidget {
  const CustomerRegisterFields({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.usernameController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.referralController,
    required this.obscurePassword,
    required this.onToggleObscurePassword,
    required this.obscureConfirmPassword,
    required this.onToggleObscureConfirmPassword,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final TextEditingController referralController;
  final bool obscurePassword;
  final VoidCallback onToggleObscurePassword;
  final bool obscureConfirmPassword;
  final VoidCallback onToggleObscureConfirmPassword;

  @override
  State<CustomerRegisterFields> createState() => _CustomerRegisterFieldsState();
}

class _CustomerRegisterFieldsState extends State<CustomerRegisterFields> {
  bool get _hasMinLength =>
      CustomerRegistrationValidator.hasMinPasswordLength(
        widget.passwordController.text,
      );

  bool get _hasLettersAndNumbers =>
      CustomerRegistrationValidator.hasLettersAndNumbers(
        widget.passwordController.text,
      );

  bool get _passwordsMatch =>
      widget.confirmPasswordController.text.isNotEmpty &&
      widget.passwordController.text == widget.confirmPasswordController.text;

  @override
  void initState() {
    super.initState();

    widget.passwordController.addListener(_refreshPasswordState);
    widget.confirmPasswordController.addListener(_refreshPasswordState);
  }

  void _refreshPasswordState() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.passwordController.removeListener(_refreshPasswordState);
    widget.confirmPasswordController.removeListener(_refreshPasswordState);
    super.dispose();
  }

  String? _validateName(String? value) =>
      CustomerRegistrationValidator.validateName(value);

  String? _validateEmail(String? value) =>
      CustomerRegistrationValidator.validateEmail(value);

  String? _validateUsername(String? value) =>
      CustomerRegistrationValidator.validateUsername(value);

  String? _validatePhone(String? value) =>
      CustomerRegistrationValidator.validatePhone(value);

  String? _validatePassword(String? value) =>
      CustomerRegistrationValidator.validatePassword(value);

  String? _validateConfirmPassword(String? value) =>
      CustomerRegistrationValidator.validateConfirmPassword(
        value,
        widget.passwordController.text,
      );

  Widget _buildPasswordRule(String text, bool passed) {
    final color = passed
        ? Colors.green
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            passed ? Icons.check_circle : Icons.circle_outlined,
            size: 16,
            color: color,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordGuide() {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm, left: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Password must contain:',
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          _buildPasswordRule('At least 8 characters', _hasMinLength),
          _buildPasswordRule(
            'A mix of letters and numbers',
            _hasLettersAndNumbers,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTextField(
          label: 'Full Name',
          hintText: 'e.g. David Osagie Enabulele',
          controller: widget.nameController,
          validator: _validateName,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          prefixIcon: const HugeIcon(
            icon: HugeIcons.strokeRoundedUser,
            color: AppColors.grey,
            size: 16,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Username',
          hintText: 'Enter your username',
          controller: widget.usernameController,
          validator: _validateUsername,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          prefixIcon: const HugeIcon(
            icon: HugeIcons.strokeRoundedUser02,
            color: AppColors.grey,
            size: 16,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Email Address',
          hintText: 'Enter your email',
          controller: widget.emailController,
          keyboardType: TextInputType.emailAddress,
          minLines: 1,
          maxLines: 2,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          enableSuggestions: false,
          validator: _validateEmail,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          prefixIcon: const HugeIcon(
            icon: HugeIcons.strokeRoundedMail01,
            color: AppColors.grey,
            size: 16,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Phone Number',
          hintText: 'Enter your phone number',
          controller: widget.phoneController,
          keyboardType: TextInputType.phone,
          validator: _validatePhone,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          prefixIcon: const HugeIcon(
            icon: HugeIcons.strokeRoundedCall,
            color: AppColors.grey,
            size: 16,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Password',
          hintText: 'Create a secure password',
          controller: widget.passwordController,
          obscureText: widget.obscurePassword,
          validator: _validatePassword,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          prefixIcon: const HugeIcon(
            icon: HugeIcons.strokeRoundedLockPassword,
            color: AppColors.grey,
            size: 16,
          ),
          suffixIcon: IconButton(
            icon: HugeIcon(
              icon: widget.obscurePassword
                  ? HugeIcons.strokeRoundedView
                  : HugeIcons.strokeRoundedViewOffSlash,
              color: AppColors.grey,
              size: 16,
            ),
            onPressed: widget.onToggleObscurePassword,
          ),
        ),
        _buildPasswordGuide(),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Confirm Password',
          hintText: 'Re-enter your password',
          controller: widget.confirmPasswordController,
          obscureText: widget.obscureConfirmPassword,
          validator: _validateConfirmPassword,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          prefixIcon: const HugeIcon(
            icon: HugeIcons.strokeRoundedLockPassword,
            color: AppColors.grey,
            size: 16,
          ),
          suffixIcon: IconButton(
            icon: HugeIcon(
              icon: widget.obscureConfirmPassword
                  ? HugeIcons.strokeRoundedView
                  : HugeIcons.strokeRoundedViewOffSlash,
              color: AppColors.grey,
              size: 16,
            ),
            onPressed: widget.onToggleObscureConfirmPassword,
          ),
        ),
        if (widget.confirmPasswordController.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.xs,
              left: AppSpacing.xs,
            ),
            child: Row(
              children: [
                Icon(
                  _passwordsMatch ? Icons.check_circle : Icons.info_outline,
                  size: 16,
                  color: _passwordsMatch
                      ? Colors.green
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  _passwordsMatch
                      ? 'Passwords match'
                      : 'Passwords do not match yet',
                  style: AppTypography.bodySmall.copyWith(
                    color: _passwordsMatch
                        ? Colors.green
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        ReferralSignupField(controller: widget.referralController),
      ],
    );
  }
}

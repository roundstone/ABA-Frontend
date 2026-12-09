import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/customer_registration_validator.dart';
import '../../../auth/presentation/widgets/auth_password_requirements.dart';

/// Collapsible Change Password section under Settings > Security.
class ChangePasswordSection extends ConsumerStatefulWidget {
  const ChangePasswordSection({super.key});

  @override
  ConsumerState<ChangePasswordSection> createState() =>
      _ChangePasswordSectionState();
}

class _ChangePasswordSectionState extends ConsumerState<ChangePasswordSection> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _isExpanded = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _newCtrl.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _newCtrl.removeListener(_refresh);
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String? _validateNewPassword(String? value) {
    final baseError = CustomerRegistrationValidator.validatePassword(value);
    if (baseError != null) return baseError;
    if (value != null &&
        _currentCtrl.text.isNotEmpty &&
        value == _currentCtrl.text) {
      return 'New password must be different from your current password.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_newCtrl.text == _currentCtrl.text) {
      AppSnackbar.error(
        context,
        'New password must be different from your current password.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final success = await ref.read(authStateProvider.notifier).changePassword(
          currentPassword: _currentCtrl.text,
          newPassword: _newCtrl.text,
          confirmPassword: _confirmCtrl.text,
        );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      _currentCtrl.clear();
      _newCtrl.clear();
      _confirmCtrl.clear();
      setState(() => _isExpanded = false);
      AppSnackbar.success(context, 'Password updated successfully.');
    } else {
      final err =
          ref.read(authStateProvider).errorMessage ?? 'Failed to update password.';
      AppSnackbar.error(context, err);
    }
  }

  Widget _eyeButton(bool obscure, VoidCallback onToggle) {
    return IconButton(
      icon: HugeIcon(
        icon: obscure
            ? HugeIcons.strokeRoundedView
            : HugeIcons.strokeRoundedViewOffSlash,
        color: AppColors.grey,
        size: 16,
      ),
      onPressed: onToggle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: false,
        onExpansionChanged: (expanded) =>
            setState(() => _isExpanded = expanded),
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        leading: const Icon(Icons.lock_outline, size: 20),
        title: const Text('Change Password'),
        subtitle: Text(
          _isExpanded ? 'Enter your current and new password' : 'Tap to update your password',
          style: AppTypography.caption.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.grey,
          ),
        ),
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Current Password *',
                  hintText: 'Enter current password',
                  controller: _currentCtrl,
                  obscureText: _obscureCurrent,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Current password is required.' : null,
                  suffixIcon: _eyeButton(
                    _obscureCurrent,
                    () => setState(() => _obscureCurrent = !_obscureCurrent),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: 'New Password *',
                  hintText: 'Enter new password',
                  controller: _newCtrl,
                  obscureText: _obscureNew,
                  validator: _validateNewPassword,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  suffixIcon: _eyeButton(
                    _obscureNew,
                    () => setState(() => _obscureNew = !_obscureNew),
                  ),
                ),
                AuthPasswordRequirements(password: _newCtrl.text),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: 'Confirm New Password *',
                  hintText: 'Re-enter new password',
                  controller: _confirmCtrl,
                  obscureText: _obscureConfirm,
                  validator: (v) =>
                      CustomerRegistrationValidator.validateConfirmPassword(
                    v,
                    _newCtrl.text,
                  ),
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  suffixIcon: _eyeButton(
                    _obscureConfirm,
                    () => setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton.primary(
                  label: 'Update Password',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

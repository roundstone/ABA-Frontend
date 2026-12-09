import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';

class ReferralKycStepView extends StatelessWidget {
  const ReferralKycStepView({
    super.key,
    required this.idType,
    required this.ninController,
    required this.idUploaded,
    required this.addressUploaded,
    required this.onIdTypeChanged,
    required this.onUploadId,
    required this.onUploadAddress,
    required this.onSubmit,
    this.onCancel,
    this.idFileName,
    this.addressFileName,
    this.dobController,
    this.nationalityController,
    this.addressController,
    this.cityController,
    this.stateController,
    this.lgaController,
    this.isSubmitting = false,
  });

  final String idType;
  final TextEditingController ninController;
  final bool idUploaded;
  final bool addressUploaded;
  final ValueChanged<String> onIdTypeChanged;
  final VoidCallback onUploadId;
  final VoidCallback onUploadAddress;
  final VoidCallback onSubmit;
  final VoidCallback? onCancel;
  final String? idFileName;
  final String? addressFileName;
  final TextEditingController? dobController;
  final TextEditingController? nationalityController;
  final TextEditingController? addressController;
  final TextEditingController? cityController;
  final TextEditingController? stateController;
  final TextEditingController? lgaController;
  final bool isSubmitting;

  ({
    String label,
    String hint,
    TextInputType keyboardType,
    int maxLength,
    List<TextInputFormatter> formatters,
  }) _idFieldSpec(String type) {
    switch (type) {
      case "Voter's Card":
        return (
          label: "VOTER'S CARD VIN",
          hint: '19-character VIN',
          keyboardType: TextInputType.text,
          maxLength: 19,
          formatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
            LengthLimitingTextInputFormatter(19),
          ],
        );
      case "Driver's License":
        return (
          label: "DRIVER'S LICENSE NUMBER",
          hint: 'Driver\'s license number',
          keyboardType: TextInputType.text,
          maxLength: 16,
          formatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9-]')),
            LengthLimitingTextInputFormatter(16),
          ],
        );
      case 'International Passport':
        return (
          label: 'PASSPORT NUMBER',
          hint: '9-character passport number',
          keyboardType: TextInputType.text,
          maxLength: 9,
          formatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
            LengthLimitingTextInputFormatter(9),
          ],
        );
      case 'National Identity Number (NIN)':
      default:
        return (
          label: 'NIN',
          hint: '11-digit NIN',
          keyboardType: TextInputType.number,
          maxLength: 11,
          formatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(11),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idSpec = _idFieldSpec(idType);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(isDark ? 45 : 22),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.how_to_reg_outlined,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Step 1 of 2: KYC Verification',
                    style: AppTypography.h5.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Provide identity and address details to activate commission earning.',
                    style: AppTypography.caption.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        const _FieldLabel(text: 'IDENTIFICATION DOCUMENT TYPE'),
        const SizedBox(height: AppSpacing.xs),
        DropdownButtonFormField<String>(
          initialValue: idType,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: isDark ? AppColors.darkFormBg : Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: AppSpacing.borderRadiusMD,
              borderSide: BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: AppSpacing.borderRadiusMD,
              borderSide: BorderSide(
                color: AppColors.primary,
                width: 2,
              ),
            ),
          ),
          items: const [
            DropdownMenuItem(
              value: 'National Identity Number (NIN)',
              child: Text('National Identity Number (NIN)'),
            ),
            DropdownMenuItem(
              value: 'Voter\'s Card',
              child: Text('Voter\'s Card'),
            ),
            DropdownMenuItem(
              value: 'Driver\'s License',
              child: Text('Driver\'s License'),
            ),
            DropdownMenuItem(
              value: 'International Passport',
              child: Text('International Passport'),
            ),
          ],
          onChanged: isSubmitting
              ? null
              : (v) {
                  if (v != null && v != idType) {
                    ninController.clear();
                    onIdTypeChanged(v);
                  }
                },
        ),
        const SizedBox(height: AppSpacing.md),
        _FieldLabel(text: idSpec.label),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(
          hintText: idSpec.hint,
          controller: ninController,
          keyboardType: idSpec.keyboardType,
          maxLength: idSpec.maxLength,
          inputFormatters: idSpec.formatters,
          enabled: !isSubmitting,
        ),
        const SizedBox(height: AppSpacing.md),
        _uploadTile(
          title: 'Proof of Identity (Government ID)',
          fileName: idUploaded && (idFileName?.isNotEmpty ?? false)
              ? idFileName
              : null,
          onTap: onUploadId,
          isDark: isDark,
        ),
        const SizedBox(height: AppSpacing.sm),
        _uploadTile(
          title: 'Proof of Address (Utility Bill)',
          fileName: addressUploaded && (addressFileName?.isNotEmpty ?? false)
              ? addressFileName
              : null,
          onTap: onUploadAddress,
          isDark: isDark,
        ),
        const SizedBox(height: AppSpacing.lg),
        Divider(
          height: 1,
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: AppButton.outlined(
                label: 'Cancel',
                onPressed: isSubmitting
                    ? null
                    : (onCancel ?? () => Navigator.of(context).pop()),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 4,
              child: AppButton.primary(
                label: isSubmitting ? 'Submitting...' : 'Continue to Fee Payment',
                isLoading: isSubmitting,
                onPressed: isSubmitting ? null : onSubmit,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _uploadTile({
    required String title,
    required String? fileName,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    final hasFile = fileName != null && fileName.isNotEmpty;
    return InkWell(
      onTap: isSubmitting ? null : onTap,
      borderRadius: AppSpacing.borderRadiusMD,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkFormBg : AppColors.surface2,
          borderRadius: AppSpacing.borderRadiusMD,
          border: Border.all(
            color: hasFile
                ? AppColors.success.withAlpha(120)
                : (isDark ? AppColors.darkBorder : AppColors.border),
          ),
        ),
        child: Row(
          children: [
            HugeIcon(
              icon: hasFile
                  ? HugeIcons.strokeRoundedCheckmarkCircle02
                  : HugeIcons.strokeRoundedFile01,
              color: hasFile ? AppColors.success : AppColors.grey,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasFile ? fileName : 'Click to select document',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: hasFile
                          ? AppColors.success
                          : (isDark ? AppColors.darkTextSecondary : AppColors.grey),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            HugeIcon(
              icon: HugeIcons.strokeRoundedUpload01,
              color: hasFile ? AppColors.success : AppColors.grey,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: text,
        style: AppTypography.label.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: AppColors.error),
          ),
        ],
      ),
    );
  }
}

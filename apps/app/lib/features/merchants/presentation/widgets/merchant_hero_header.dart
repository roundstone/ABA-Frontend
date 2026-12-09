import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/config/app_brand.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Clean Naijahands directory header with editorial typography and search input.
class MerchantHeroHeader extends StatelessWidget {
  const MerchantHeroHeader({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
  });

  final String searchQuery;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${AppBrand.name.toUpperCase()} DIRECTORY',
            style: AppTypography.label.copyWith(
              color: isDark ? AppColors.darkSuccess : AppColors.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text.rich(
            TextSpan(
              style: AppTypography.h2.copyWith(
                color: isDark ? Colors.white : AppColors.onBackground,
                height: 1.15,
              ),
              children: [
                const TextSpan(text: 'Discover '),
                TextSpan(
                  text: 'trusted ',
                  style: AppTypography.editorialItalic.copyWith(
                    fontSize: 30,
                    color: AppColors.accentOrange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const TextSpan(text: 'Nigerian businesses.'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: 36,
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.accentOrange,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Shop directly from verified local makers, artisans, and wholesalers.',
            style: AppTypography.bodySmall.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.grey,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _HeroSearchInput(
            query: searchQuery,
            onChanged: onSearchChanged,
          ),
        ],
      ),
    );
  }
}

class _HeroSearchInput extends StatefulWidget {
  const _HeroSearchInput({
    required this.query,
    required this.onChanged,
  });

  final String query;
  final ValueChanged<String> onChanged;

  @override
  State<_HeroSearchInput> createState() => _HeroSearchInputState();
}

class _HeroSearchInputState extends State<_HeroSearchInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
  }

  @override
  void didUpdateWidget(covariant _HeroSearchInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != _controller.text) {
      _controller.text = widget.query;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkFormBg : AppColors.formBg,
        borderRadius: AppSpacing.borderRadiusMD,
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        style: AppTypography.bodyMedium.copyWith(
          color: isDark ? Colors.white : AppColors.onBackground,
        ),
        decoration: InputDecoration(
          hintText: 'Search by name, city or state...',
          hintStyle: AppTypography.bodySmall.copyWith(
            color: AppColors.textSubtle,
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: AppSpacing.sm),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedSearch01,
              color: AppColors.grey,
              size: 20,
            ),
          ),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedCancel01,
                    color: AppColors.grey,
                    size: 18,
                  ),
                  onPressed: () {
                    _controller.clear();
                    widget.onChanged('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}

import 'package:app/features/auth/presentation/utils/auth_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/safe_navigation.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/notification_icon_button.dart';
import '../../../auth/application/auth_providers.dart';
import '../../domain/customer_entities.dart';

class DashboardHeader extends ConsumerWidget {
  const DashboardHeader({super.key, required this.profile});
  final CustomerProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);
    final rawName = user?.name.trim() ?? '';
    final nameParts = rawName.isEmpty
        ? const <String>[]
        : rawName.split(RegExp(r'\s+'));
    final displayName = nameParts.isNotEmpty
        ? nameParts.first
        : profile.firstName;
    final initials = nameParts.length >= 2
        ? '${nameParts.first[0]}${nameParts.last[0]}'.toUpperCase()
        : nameParts.length == 1
        ? nameParts.first.substring(0, nameParts.first.length >= 2 ? 2 : 1).toUpperCase()
        : profile.initials;

    return SliverAppBar(
      expandedHeight: 148,
      pinned: true,
      stretch: true,
      elevation: 0,
      backgroundColor: isDark ? const Color(0xFF0E1D12) : AppColors.primary,
      leading: Padding(
        padding: const EdgeInsets.only(left: AppSpacing.xs),
        child: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(24),
              shape: BoxShape.circle,
            ),
            child: const HugeIcon(
              icon: HugeIcons.strokeRoundedArrowLeft01,
              color: Colors.white,
              size: 18,
            ),
          ),
          tooltip: 'Back',
          onPressed: () => context.popOrGo('/home'),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF0E1D12), const Color(0xFF071109)]
                  : [AppColors.primary, const Color(0xFF064E1B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withAlpha(110),
                          width: 1.5,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white.withAlpha(32),
                        child: Text(
                          initials,
                          style: AppTypography.h5.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Welcome back,',
                            style: AppTypography.editorialItalic.copyWith(
                              color: Colors.white.withAlpha(215),
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            displayName,
                            style: AppTypography.h3.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      actionsIconTheme: IconThemeData(color: cs.onPrimary),
      actions: [
        const NotificationIconButton(color: Colors.white),
        IconButton(
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedLogout01,
            color: Colors.white,
            size: AppSpacing.iconSizeMD,
          ),
          tooltip: 'Logout',
          onPressed: () => confirmLogout(context, ref),
        ),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_colors.dart';
import '../application/referral_activation_provider.dart';
import 'more_menu_sheet.dart';

/// Shell scaffold that wraps all customer-facing tabs and renders the
/// floating bottom navigation bar.
class CustomerShell extends ConsumerWidget {
  const CustomerShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(BuildContext context, int branchIndex) {
    if (branchIndex == 3) {
      // "More" tab – show the overlay sheet instead of navigating
      showMoreMenu(context);
      return;
    }
    navigationShell.goBranch(
      branchIndex,
      initialLocation: branchIndex == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isKycApproved = ref.watch(isKycApprovedProvider);
    final location = GoRouterState.of(context).matchedLocation;
    final isProfileRoute = location.startsWith('/account') ||
        location == '/settings' ||
        location.startsWith('/referrals');

    return PopScope(
      canPop: navigationShell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (navigationShell.currentIndex != 0) {
          navigationShell.goBranch(0);
        }
      },
      child: Scaffold(
        body: navigationShell,
        extendBody: true, // let body draw behind the nav bar
        bottomNavigationBar: _FloatingNavBar(
          currentIndex: navigationShell.currentIndex,
          showWallet: isKycApproved,
          highlightMore: isProfileRoute,
          onTap: (branchIdx) => _onTap(context, branchIdx),
        ),
      ),
    );
  }
}

// ─── Floating nav bar ────────────────────────────────────────────────────

class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({
    required this.currentIndex,
    required this.showWallet,
    required this.highlightMore,
    required this.onTap,
  });

  final int currentIndex;
  final bool showWallet;
  final bool highlightMore;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = <(int branchIndex, _NavItem item)>[
      (0, const _NavItem(icon: HugeIcons.strokeRoundedHome01, label: 'Home')),
      (1, const _NavItem(icon: HugeIcons.strokeRoundedStore01, label: 'Shop')),
      if (showWallet)
        (2, const _NavItem(icon: HugeIcons.strokeRoundedWallet01, label: 'Wallet')),
      (3, const _NavItem(icon: HugeIcons.strokeRoundedMenu01, label: 'More')),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: showWallet ? 340 : 272),
            child: Container(
              height: 58,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withAlpha(18)
                      : AppColors.border.withAlpha(180),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 90 : 18),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: items.map((entry) {
                  final branchIdx = entry.$1;
                  final item = entry.$2;
                  final isSelected =
                      (branchIdx == currentIndex && branchIdx != 3) ||
                      (branchIdx == 3 && highlightMore);
                  return Expanded(
                    child: _NavButton(
                      item: item,
                      isSelected: isSelected,
                      onTap: () => onTap(branchIdx),
                      primaryColor: isDark ? AppColors.secondary : cs.primary,
                      isDark: isDark,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.primaryColor,
    required this.isDark,
  });

  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;
  final Color primaryColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final activeColor = primaryColor;
    final inactiveColor =
        isDark ? Colors.white.withAlpha(120) : Colors.black.withAlpha(100);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppSpacing.animationFast,
        curve: Curves.easeOutCubic,
        height: double.infinity,
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withAlpha(isDark ? 34 : 20)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(
              icon: item.icon,
              size: isSelected ? 22 : 20,
              color: isSelected ? activeColor : inactiveColor,
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(
                fontSize: 10.5,
                color: isSelected ? activeColor : inactiveColor,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.label});
  final List<List<dynamic>> icon;
  final String label;
}

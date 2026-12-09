import 'package:app/core/network/dio_client.dart';
import 'package:app/features/wallet/presentation/widgets/fund_wallet_sheet.dart';
import 'package:app/features/wallet/presentation/widgets/wallet_balance_card.dart';
import 'package:app/features/wallet/presentation/widgets/withdraw_wallet_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/shared_preferences_provider.dart';
import '../../../core/router/safe_navigation.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../account/application/orders_providers.dart';
import '../../account/domain/customer_order.dart';
import '../../auth/application/auth_providers.dart';
import '../../rewards/application/rewards_providers.dart';
import '../../wallet/application/wallet_providers.dart';
import '../application/customer_providers.dart' hide customerOrdersProvider;
import '../application/referral_activation_provider.dart';
import '../domain/customer_entities.dart' as customer_domain;
import 'referrals_screen.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/dashboard_overview_metrics.dart';
import 'widgets/dashboard_quick_actions.dart';
import 'widgets/dashboard_recent_orders.dart';
import 'widgets/dashboard_recent_transactions.dart';
import 'widgets/kyc_modals.dart';
import 'widgets/referral_activation_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final walletInfoAsync = ref.watch(walletInfoProvider);
    final shoppingCreditsAsync = ref.watch(shoppingCreditsProvider);
    final walletTransactionsAsync = ref.watch(walletTransactionsProvider);
    final ordersAsync = ref.watch(customerOrdersProvider);
    final referralAsync = ref.watch(referralDataProvider);
    final rewardSummaryAsync = ref.watch(rewardSummaryProvider);
    final currentUser = ref.watch(currentUserProvider);
    final isKycApproved = ref.watch(isKycApprovedProvider);

    if (isKycApproved && currentUser != null) {
      final prefs = ref.read(sharedPreferencesProvider);
      final introKey = 'kyc_unlocked_intro_shown_${currentUser.id}';
      if (prefs != null && !(prefs.getBool(introKey) ?? false)) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (!context.mounted) return;
          await prefs.setBool(introKey, true);
          if (context.mounted) {
            await showKycUnlockedIntroModal(context);
          }
        });
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: PopScope(
        canPop: context.canPopSafely,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          context.popOrGo('/home');
        },
        child: summaryAsync.when(
          loading: () => const LoadingState(message: 'Loading dashboard…'),
          error: (e, _) => ErrorState(
            message: 'Could not load dashboard.\n${e.toString()}',
            onRetry: () {
              ref.invalidate(dashboardSummaryProvider);
              ref.invalidate(walletInfoProvider);
              ref.invalidate(customerOrdersProvider);
            },
          ),
          data: (summary) => RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(dashboardSummaryProvider);
              ref.invalidate(walletInfoProvider);
              ref.invalidate(walletTransactionsProvider);
              ref.invalidate(customerOrdersProvider);
              ref.invalidate(referralDataProvider);
              ref.invalidate(rewardSummaryProvider);
              await ref.read(dashboardSummaryProvider.future);
            },
            child: _DashboardBody(
              profile: currentUser == null
                  ? summary.profile
                  : customer_domain.CustomerProfile(
                      id: currentUser.id,
                      firstName: currentUser.name.trim().split(RegExp(r'\s+')).first,
                      lastName: currentUser.name.trim().split(RegExp(r'\s+')).skip(1).join(' '),
                      email: currentUser.email,
                      phone: currentUser.phone,
                      referralCode: currentUser.referralCode ?? summary.profile.referralCode,
                    ),
              walletInfoAsync: walletInfoAsync,
              shoppingCreditsAsync: shoppingCreditsAsync,
              orders: ordersAsync.value ?? [],
              isOrdersLoading: ordersAsync.isLoading,
              transactions: walletTransactionsAsync.value ?? [],
              isTransactionsLoading: walletTransactionsAsync.isLoading,
              referralEarned:
                  referralAsync.value?.metrics.totalEarned.toDouble() ?? 0.0,
              networkMembersCount:
                  referralAsync.value?.metrics.totalNetwork ?? 0,
              rewardPoints: rewardSummaryAsync.value?.available ?? 0,
              isKycApproved: isKycApproved,
              ref: ref,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.profile,
    required this.walletInfoAsync,
    required this.shoppingCreditsAsync,
    required this.orders,
    required this.isOrdersLoading,
    required this.transactions,
    required this.isTransactionsLoading,
    required this.referralEarned,
    required this.networkMembersCount,
    required this.rewardPoints,
    required this.isKycApproved,
    required this.ref,
  });

  final customer_domain.CustomerProfile profile;
  final AsyncValue<WalletInfo> walletInfoAsync;
  final AsyncValue<ShoppingCreditInfo> shoppingCreditsAsync;
  final List<CustomerOrder> orders;
  final bool isOrdersLoading;
  final List<dynamic> transactions;
  final bool isTransactionsLoading;
  final double referralEarned;
  final int networkMembersCount;
  final int rewardPoints;
  final bool isKycApproved;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final activeOrdersCount = orders
        .where(
          (o) =>
              o.status == OrderStatus.pending ||
              o.status == OrderStatus.shippedOrReadyForPickup,
        )
        .length;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        DashboardHeader(profile: profile),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.md,
          ),
          sliver: SliverToBoxAdapter(
            child: isKycApproved
                ? WalletBalanceCard(
                    info: walletInfoAsync.valueOrNull,
                    credits: shoppingCreditsAsync.valueOrNull,
                    isLoading: walletInfoAsync.isLoading,
                    isCreditsLoading: shoppingCreditsAsync.isLoading,
                    errorMessage:
                        walletInfoAsync.hasError &&
                            walletInfoAsync.valueOrNull == null
                        ? ApiError.toUserFriendlyMessage(walletInfoAsync.error)
                        : null,
                    onRetry: () {
                      ref.invalidate(walletInfoProvider);
                      ref.invalidate(shoppingCreditsProvider);
                    },
                    onFund: () => FundWalletSheet.show(context),
                    onWithdraw: () => WithdrawWalletSheet.show(
                      context,
                      availableBalance:
                          walletInfoAsync.valueOrNull?.balance ?? 0.0,
                    ),
                  )
                : const ReferralActivationCard(),
          ),
        ),
        if (isKycApproved) ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            sliver: SliverToBoxAdapter(
              child: DashboardOverviewMetrics(
                activeOrdersCount: activeOrdersCount,
                referralEarned: referralEarned,
                networkMembersCount: networkMembersCount,
                rewardPoints: rewardPoints,
              ),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
              0,
            ),
            sliver: SliverToBoxAdapter(child: DashboardQuickActions()),
          ),
        ],
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
            isKycApproved ? 0 : AppSpacing.xxl + 80,
          ),
          sliver: SliverToBoxAdapter(
            child: DashboardRecentOrders(
              orders: orders,
              isLoading: isOrdersLoading,
            ),
          ),
        ),
        if (isKycApproved)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.xxl + 80, // Clearance for bottom floating navigation bar
            ),
            sliver: SliverToBoxAdapter(
              child: DashboardRecentTransactions(
                transactions: transactions.cast(),
                isLoading: isTransactionsLoading,
              ),
            ),
          ),
      ],
    );
  }
}

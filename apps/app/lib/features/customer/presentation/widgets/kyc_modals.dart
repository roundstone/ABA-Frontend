import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';

/// Explains what the Referrals program is and how it ties to KYC (Item 10).
Future<void> showKycReferralExplainerModal(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.info_outline, color: AppColors.primary),
          SizedBox(width: AppSpacing.sm),
          Expanded(child: Text('Referrals & KYC Explained')),
        ],
      ),
      content: const SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ExplainerPoint(
              title: '1. What is the Referrals Program?',
              body:
                  'Share your personal referral link with shoppers and businesses. Whenever someone in your network completes a verified purchase, you earn commissions directly into your wallet.',
            ),
            SizedBox(height: AppSpacing.sm),
            _ExplainerPoint(
              title: '2. Why is KYC required?',
              body:
                  'To protect your earnings and comply with Nigerian financial regulations, wallet payouts, linked bank accounts, and referral commissions stay hidden until your identity (KYC) is verified and approved.',
            ),
            SizedBox(height: AppSpacing.sm),
            _ExplainerPoint(
              title: '3. What happens after approval?',
              body:
                  'Once your KYC is approved, your Wallet, Bank Accounts, Transaction History, and Referral Network tools unlock automatically.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Got it'),
        ),
      ],
    ),
  );
}

/// Shown once after KYC is approved to introduce unlocked features (Item 9).
Future<void> showKycUnlockedIntroModal(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.verified_rounded, color: AppColors.success),
          SizedBox(width: AppSpacing.sm),
          Expanded(child: Text('Referrals & Wallet Unlocked!')),
        ],
      ),
      content: const SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Congratulations! Your KYC verification is approved. You now have full access to:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: AppSpacing.sm),
            _ExplainerPoint(
              title: 'Referral Network & Invite Code',
              body: 'Invite friends & merchants and track your upline/downline tree.',
            ),
            SizedBox(height: AppSpacing.xs),
            _ExplainerPoint(
              title: 'Commission Earnings & Ledger',
              body: 'Earn commissions on qualifying purchases with full payout visibility.',
            ),
            SizedBox(height: AppSpacing.xs),
            _ExplainerPoint(
              title: 'Wallet, Bank Accounts & Withdrawals',
              body: 'Link your bank account, view transactions, and withdraw your earnings.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Explore Later'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(ctx).pop();
            context.push('/referrals');
          },
          child: const Text('View Referrals'),
        ),
      ],
    ),
  );
}

/// Gate view shown when a user visits Wallet or Referrals before KYC approval.
class KycLockedGateView extends StatelessWidget {
  const KycLockedGateView({
    super.key,
    required this.featureName,
  });

  final String featureName;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const HugeIcon(
                icon: HugeIcons.strokeRoundedShieldKey,
                color: AppColors.primary,
                size: 40,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Complete KYC to Unlock $featureName',
              style: AppTypography.h5.copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Wallet, linked bank accounts, transactions, and referral commissions are available once your KYC verification is approved.',
              style: AppTypography.bodySmall.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.grey,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton.primary(
              label: 'Go to KYC Verification',
              onPressed: () => context.push('/account/kyc'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () => showKycReferralExplainerModal(context),
              child: const Text('How Referrals & KYC Work'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExplainerPoint extends StatelessWidget {
  const _ExplainerPoint({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          body,
          style: AppTypography.caption.copyWith(height: 1.4),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../core/config/app_brand.dart';
import '../../../core/router/safe_navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_links.dart';

enum LegalDocumentType { terms, privacy }

/// Populated Terms of Service and Privacy Policy screen.
class LegalPolicyScreen extends StatefulWidget {
  const LegalPolicyScreen({
    super.key,
    this.initialType = LegalDocumentType.terms,
  });

  final LegalDocumentType initialType;

  @override
  State<LegalPolicyScreen> createState() => _LegalPolicyScreenState();
}

class _LegalPolicyScreenState extends State<LegalPolicyScreen> {
  late LegalDocumentType _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialType;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sections = _selected == LegalDocumentType.terms
        ? _termsSections
        : _privacySections;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedArrowLeft01,
            color: isDark ? Colors.white : AppColors.onBackground,
            size: 20,
          ),
          onPressed: () => context.popOrGo('/home'),
        ),
        title: Text(
          _selected == LegalDocumentType.terms
              ? 'Terms of Service'
              : 'Privacy Policy',
        ),
        actions: [
          IconButton(
            tooltip: 'Open in browser',
            icon: const Icon(Icons.open_in_new, size: 20),
            onPressed: () => ExternalLinks.openUrl(
              context,
              _selected == LegalDocumentType.terms
                  ? ExternalLinks.termsUrl
                  : ExternalLinks.privacyUrl,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          SegmentedButton<LegalDocumentType>(
            segments: const [
              ButtonSegment(
                value: LegalDocumentType.terms,
                label: Text('Terms of Service'),
                icon: Icon(Icons.gavel_outlined, size: 16),
              ),
              ButtonSegment(
                value: LegalDocumentType.privacy,
                label: Text('Privacy Policy'),
                icon: Icon(Icons.privacy_tip_outlined, size: 16),
              ),
            ],
            selected: {_selected},
            onSelectionChanged: (val) => setState(() => _selected = val.first),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Last updated: December 2026',
            style: AppTypography.caption.copyWith(color: AppColors.grey),
          ),
          const SizedBox(height: AppSpacing.md),
          ...sections.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: AppSpacing.borderRadiusMD,
                  border: Border.all(
                    color: isDark ? Colors.white12 : AppColors.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      s.body,
                      style: AppTypography.bodySmall.copyWith(
                        height: 1.5,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.onBackground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _LegalSection {
  const _LegalSection(this.title, this.body);
  final String title;
  final String body;
}

final List<_LegalSection> _termsSections = [
  const _LegalSection(
    '1. Acceptance of Terms',
    'By creating an account, browsing, or purchasing on ${AppBrand.name}, you agree to be bound by these Terms of Service and our Privacy Policy. If you do not agree, please discontinue use of the platform.',
  ),
  const _LegalSection(
    '2. Accounts, Eligibility & Security',
    'You must provide accurate registration details, maintain a secure alphanumeric password, and promptly update your account information if it changes. You are responsible for all activity under your account.',
  ),
  const _LegalSection(
    '3. Orders, Payments & Fulfilment',
    'All prices are listed in Nigerian Naira (NGN). Orders placed through ${AppBrand.name} are subject to merchant stock availability and payment confirmation via our authorized payment processors.',
  ),
  const _LegalSection(
    '4. KYC, Referrals & Commissions',
    'Participation in the referral and commission program requires identity verification (KYC) and compliance with anti-fraud checks. Commissions are credited according to verified, completed transactions.',
  ),
  const _LegalSection(
    '5. Returns, Disputes & Limitation of Liability',
    'Disputes regarding defective or undelivered items must be reported through customer support within 7 days of delivery. ${AppBrand.name} is not liable for indirect or consequential damages.',
  ),
];

final List<_LegalSection> _privacySections = [
  const _LegalSection(
    '1. Information We Collect',
    'We collect account details (name, email, phone number), delivery addresses, order history, and KYC verification details (such as NIN and address records) required to provide secure commerce and payout services.',
  ),
  const _LegalSection(
    '2. How We Use Your Data',
    'Your data is used to process orders, verify identity, prevent fraud, calculate referral rewards, send order notifications, and improve platform reliability.',
  ),
  const _LegalSection(
    '3. Data Sharing & Third Parties',
    'We share only necessary details with logistics partners, payment processors (such as Paystack), and identity verification providers to complete your transactions and comply with Nigerian regulations.',
  ),
  const _LegalSection(
    '4. Data Retention & Security',
    'We protect credentials and sensitive records with encryption in transit and strict access controls. You may request account deletion at any time from Settings > Delete Account Permanently.',
  ),
  const _LegalSection(
    '5. Your Rights & Contact',
    'You may access, correct, or request deletion of your personal data in accordance with the Nigeria Data Protection Act (NDPA). Contact support@buynaija.com for privacy inquiries.',
  ),
];

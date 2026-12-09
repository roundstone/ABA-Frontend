import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../checkout/presentation/widgets/paystack_payment_sheet.dart';
import '../../../wallet/application/wallet_providers.dart';
import '../../application/referral_activation_provider.dart';
import '../../data/kyc_service.dart';
import 'referral_activation_payment_views.dart';
import 'referral_activation_steps.dart';

/// Interactive modal sheet to complete KYC and Pay Referral Activation Fee.
class ReferralActivationSheet extends ConsumerStatefulWidget {
  const ReferralActivationSheet({super.key, this.initialStep = 0});

  final int initialStep;

  static Future<void> show(BuildContext context, {int initialStep = 0}) =>
      showModalBottomSheet(
        context: rootNavigatorKey.currentContext ?? context,
        useRootNavigator: true,
        useSafeArea: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ReferralActivationSheet(initialStep: initialStep),
      );

  @override
  ConsumerState<ReferralActivationSheet> createState() =>
      _ReferralActivationSheetState();
}

class _ReferralActivationSheetState
    extends ConsumerState<ReferralActivationSheet> {
  int _step = 0; // 0: KYC, 1: Payment, 2: Success
  final _ninController = TextEditingController(),
      _dobController = TextEditingController(),
      _nationalityController = TextEditingController(text: 'Nigerian'),
      _addressController = TextEditingController(),
      _cityController = TextEditingController(),
      _stateController = TextEditingController(),
      _lgaController = TextEditingController();

  String _idType = 'National Identity Number (NIN)';
  bool _idUploaded = false, _addressUploaded = false;
  String _idFileName = '';
  String _addressFileName = '';
  KycUploadDocument? _idUploadDoc, _addressUploadDoc;
  bool _isSubmittingKyc = false, _isProcessingPayment = false;

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep;
    _prefillFromExistingProfile();
  }

  Future<void> _prefillFromExistingProfile() async {
    try {
      final profile = await ref.read(kycProfileProvider.future);
      final docs = await ref.read(kycDocumentsProvider.future);
      if (!mounted) return;
      setState(() {
        void setIf(TextEditingController c, String? v) {
          if (v?.isNotEmpty == true) c.text = v!;
        }
        setIf(_dobController, profile.dateOfBirth);
        setIf(_nationalityController, profile.nationality);
        setIf(_addressController, profile.residentialAddress);
        setIf(_cityController, profile.city);
        setIf(_stateController, profile.state);
        setIf(_lgaController, profile.lga);
        for (final doc in docs) {
          if (doc.documentReference != null &&
              doc.documentReference!.trim().isNotEmpty &&
              doc.documentReference!.trim() != '12345678901') {
            setIf(_ninController, doc.documentReference);
          }
          if (doc.originalName?.isNotEmpty == true) {
            if (doc.documentType == 4) {
              _addressFileName = doc.originalName!;
              _addressUploaded = true;
            } else {
              _idFileName = doc.originalName!;
              _idUploaded = true;
            }
          }
        }
      });
    } catch (_) {}
  }

  bool get _isAlreadyPaid {
    final profile = ref.read(optionalKycProfileProvider).valueOrNull;
    final credit = ref.read(shoppingCreditsProvider).valueOrNull;
    return (profile?.isActivationPaid ?? false) || (credit?.isActivated ?? false);
  }

  @override
  void dispose() {
    for (final c in [_ninController, _dobController, _nationalityController, _addressController, _cityController, _stateController, _lgaController]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDocument(bool isIdentity) async {
    try {
      final doc = await pickKycDocument();
      if (!mounted || doc == null) return;
      setState(() {
        if (isIdentity) {
          _idUploadDoc = doc;
          _idFileName = doc.fileName;
          _idUploaded = true;
        } else {
          _addressUploadDoc = doc;
          _addressFileName = doc.fileName;
          _addressUploaded = true;
        }
      });
    } catch (e) {
      if (mounted) AppSnackbar.error(context, 'Failed to pick file: $e');
    }
  }

  Future<void> _submitKyc() async {
    if (_ninController.text.trim().length < 8) {
      AppSnackbar.warning(context, 'Please enter a valid identification number.');
      return;
    }
    if (!_idUploaded || !_addressUploaded) {
      AppSnackbar.warning(context, 'Please upload both your ID and proof of address.');
      return;
    }
    setState(() => _isSubmittingKyc = true);
    try {
      final docs = (_idUploadDoc != null || _addressUploadDoc != null)
          ? [_idUploadDoc ?? KycUploadDocument(fileName: _idFileName), _addressUploadDoc ?? KycUploadDocument(fileName: _addressFileName)]
          : null;
      await ref.read(referralActivationProvider.notifier).submitKyc(
            ninNumber: _ninController.text.trim(), idType: _idType,
            idDocumentName: _idFileName, proofOfAddressName: _addressFileName,
            dateOfBirth: _dobController.text.trim(), nationality: _nationalityController.text.trim(),
            residentialAddress: _addressController.text.trim(), city: _cityController.text.trim(),
            stateName: _stateController.text.trim(), lga: _lgaController.text.trim(),
            uploadDocuments: docs,
          );
      if (!mounted) return;
      if (_isAlreadyPaid) {
        setState(() => _isSubmittingKyc = false);
        Navigator.of(context).pop();
        AppSnackbar.success(context, 'KYC submitted! Your activation fee is already settled.');
        return;
      }
      setState(() { _isSubmittingKyc = false; _step = 1; });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmittingKyc = false);
      AppSnackbar.error(context, ApiError.toUserFriendlyMessage(e));
    }
  }

  Future<void> _processPayment() async {
    if (_isAlreadyPaid) {
      if (mounted) { AppSnackbar.info(context, 'Activation fee is already paid.'); setState(() => _step = 2); }
      return;
    }
    setState(() => _isProcessingPayment = true);
    try {
      final notifier = ref.read(referralActivationProvider.notifier);
      final initResult = await notifier.initializeActivationPayment();
      if (!mounted) return;
      setState(() => _isProcessingPayment = false);
      final paidRef = await PaystackPaymentSheet.show(
        context,
        amount: initResult.amountNaira > 0 ? initResult.amountNaira : 5000.0,
        email: initResult.email.isNotEmpty ? initResult.email : 'customer@naijahands.com',
        reference: initResult.reference,
        authorizationUrl: initResult.authorizationUrl,
      );
      if (!mounted || paidRef == null || paidRef.isEmpty) return;
      setState(() => _isProcessingPayment = true);
      await notifier.completeActivationPayment(initResult.reference.isNotEmpty ? initResult.reference : paidRef);
      for (final p in [walletInfoProvider, shoppingCreditsProvider, walletTransactionsProvider, optionalKycProfileProvider, kycProfileProvider]) {
        ref.invalidate(p);
      }
      if (!mounted) return;
      setState(() { _isProcessingPayment = false; _step = 2; });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessingPayment = false);
      AppSnackbar.error(context, ApiError.toUserFriendlyMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final pad = EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.lg + mq.padding.bottom);

    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: mq.size.height * 0.90),
        child: Container(
          decoration: BoxDecoration(color: bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: pad,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(color: isDark ? Colors.white24 : Colors.black12, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (_step == 0)
                    ReferralKycStepView(
                      idType: _idType, ninController: _ninController, dobController: _dobController,
                      nationalityController: _nationalityController, addressController: _addressController,
                      cityController: _cityController, stateController: _stateController, lgaController: _lgaController,
                      idUploaded: _idUploaded, addressUploaded: _addressUploaded,
                      idFileName: _idFileName, addressFileName: _addressFileName,
                      isSubmitting: _isSubmittingKyc, onIdTypeChanged: (v) => setState(() => _idType = v),
                      onUploadId: () => _pickDocument(true), onUploadAddress: () => _pickDocument(false),
                      onSubmit: _submitKyc,
                      onCancel: () => Navigator.of(context).pop(),
                    ),
                  if (_step == 1)
                    ReferralPaymentStepView(isProcessing: _isProcessingPayment, onPay: _processPayment, onBack: () => setState(() => _step = 0)),
                  if (_step == 2)
                    ReferralSuccessStepView(onClose: () => Navigator.of(context).pop()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

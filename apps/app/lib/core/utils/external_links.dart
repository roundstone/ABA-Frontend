import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/app_snackbar.dart';

/// Shared external URLs and launcher helper.
class ExternalLinks {
  ExternalLinks._();

  static const String termsUrl = 'https://naijahands.com/terms';
  static const String privacyUrl = 'https://naijahands.com/privacy';
  static const String merchantOnboardingUrl =
      'https://naijahands.com/merchants/onboarding';
  static const String supportUrl = 'https://naijahands.com/contact';

  static Future<void> openUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await launchUrl(uri);
      }
    } catch (_) {
      if (context.mounted) {
        AppSnackbar.error(context, 'Could not open $url');
      }
    }
  }
}

import 'package:url_launcher/url_launcher.dart';

import 'phone_dialer.dart';

/// Implementazione reale di [PhoneDialer] basata su `url_launcher`.
/// Apre il dialer di sistema col numero precompilato (non avvia la chiamata).
/// Verificata su emulatore x86_64.
class UrlLauncherPhoneDialer implements PhoneDialer {
  const UrlLauncherPhoneDialer();

  @override
  Future<void> dial(String phone) async {
    final uri = telUri(phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

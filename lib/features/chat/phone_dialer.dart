import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Astrazione del dialer telefonico. L'implementazione reale (url_launcher `tel:`)
/// è DEFERITA: qui il default non fa nulla, così la UI resta testabile headless.
abstract class PhoneDialer {
  Future<void> dial(String phone);
}

class NoopPhoneDialer implements PhoneDialer {
  const NoopPhoneDialer();
  @override
  Future<void> dial(String phone) async {}
}

final phoneDialerProvider = Provider<PhoneDialer>((ref) => const NoopPhoneDialer());

/// Costruisce un URI `tel:` ripulendo spazi e separatori, mantenendo `+` e cifre.
/// Es. `telUri('06 7720 8977')` → `Uri(scheme: 'tel', path: '0677208977')`
///     `telUri('+39 02-1234567')` → path `+39021234567`
Uri telUri(String phone) {
  final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
  return Uri(scheme: 'tel', path: cleaned);
}

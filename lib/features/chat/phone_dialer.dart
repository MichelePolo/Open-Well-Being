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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_service.dart';

class AppSessionManager {
  static void invalidateProviders({WidgetRef? ref, ProviderContainer? container}) {
    // Hotel providers will be invalidated here once backend integration is added.
  }

  static Future<void> resetSession({WidgetRef? ref, ProviderContainer? container}) async {
    await AuthService.logout();
    invalidateProviders(ref: ref, container: container);
  }
}

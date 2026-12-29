import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/banquet_provider.dart';
import '../providers/guest_crm_provider.dart';
import '../providers/hotel_dashboard_provider.dart';
import '../providers/hotel_inventory_provider.dart';
import '../providers/hotel_property_context_provider.dart';
import '../providers/hotel_purchase_provider.dart';
import '../providers/pricing_rules_provider.dart';
import '../providers/staff_hr_provider.dart';
import 'auth_service.dart';

class AppSessionManager {
  static void invalidateProviders({WidgetRef? ref, ProviderContainer? container}) {
    void inv(dynamic provider) {
      ref?.invalidate(provider);
      container?.invalidate(provider);
    }

    container?.read(hotelPropertyContextProvider.notifier).reset();
    inv(hotelPropertyContextProvider);
    inv(hotelDashboardProvider);
    inv(banquetProvider);
    inv(hotelInventoryProvider);
    inv(hotelPurchaseProvider);
    inv(staffHrProvider);
    inv(guestCrmProvider);
    inv(pricingRulesProvider);
  }

  static Future<void> resetSession({WidgetRef? ref, ProviderContainer? container}) async {
    await AuthService.logout();
    invalidateProviders(ref: ref, container: container);
  }
}

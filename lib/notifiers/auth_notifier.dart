import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/banquet_provider.dart';
import '../providers/guest_crm_provider.dart';
import '../providers/hotel_dashboard_provider.dart';
import '../providers/hotel_inventory_provider.dart';
import '../providers/hotel_property_context_provider.dart';
import '../providers/hotel_purchase_provider.dart';
import '../providers/pricing_rules_provider.dart';
import '../providers/staff_hr_provider.dart';
import '../services/auth_service.dart';

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final String? email;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.email,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    String? email,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      email: email ?? this.email,
      error: error,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final ok = await AuthService.adminLogin(email, password);
      if (ok) _invalidateHotelProviders();
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: ok,
        email: ok ? email : null,
      );
      return ok;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  void _invalidateHotelProviders() {
    ref.invalidate(hotelPropertyContextProvider);
    ref.invalidate(hotelDashboardProvider);
    ref.invalidate(banquetProvider);
    ref.invalidate(hotelInventoryProvider);
    ref.invalidate(hotelPurchaseProvider);
    ref.invalidate(staffHrProvider);
    ref.invalidate(guestCrmProvider);
    ref.invalidate(pricingRulesProvider);
  }

  void logout() {
    _invalidateHotelProviders();
    state = const AuthState();
  }
}

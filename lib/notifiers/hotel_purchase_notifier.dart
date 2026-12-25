import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/hotel_property_context_provider.dart';
import '../screens/inventory/models/hotel_purchase_models.dart';
import '../screens/inventory/services/hotel_purchase_service.dart';

class HotelPurchaseState {
  final bool loading;
  final bool initialized;
  final String? error;
  final List<PurchaseVendor> vendors;
  final List<PurchaseRequisition> requisitions;
  final List<PurchaseOrder> orders;
  final List<Map<String, dynamic>> grns;
  final List<PurchaseInvoice> invoices;
  final List<Map<String, dynamic>> payments;
  final List<Map<String, dynamic>> returns;
  final List<Map<String, dynamic>> outstanding;
  final PurchaseAnalyticsSummary analytics;

  const HotelPurchaseState({
    this.loading = false,
    this.initialized = false,
    this.error,
    this.vendors = const [],
    this.requisitions = const [],
    this.orders = const [],
    this.grns = const [],
    this.invoices = const [],
    this.payments = const [],
    this.returns = const [],
    this.outstanding = const [],
    this.analytics = const PurchaseAnalyticsSummary(),
  });

  HotelPurchaseState copyWith({
    bool? loading,
    bool? initialized,
    String? error,
    bool clearError = false,
    List<PurchaseVendor>? vendors,
    List<PurchaseRequisition>? requisitions,
    List<PurchaseOrder>? orders,
    List<Map<String, dynamic>>? grns,
    List<PurchaseInvoice>? invoices,
    List<Map<String, dynamic>>? payments,
    List<Map<String, dynamic>>? returns,
    List<Map<String, dynamic>>? outstanding,
    PurchaseAnalyticsSummary? analytics,
  }) =>
      HotelPurchaseState(
        loading: loading ?? this.loading,
        initialized: initialized ?? this.initialized,
        error: clearError ? null : (error ?? this.error),
        vendors: vendors ?? this.vendors,
        requisitions: requisitions ?? this.requisitions,
        orders: orders ?? this.orders,
        grns: grns ?? this.grns,
        invoices: invoices ?? this.invoices,
        payments: payments ?? this.payments,
        returns: returns ?? this.returns,
        outstanding: outstanding ?? this.outstanding,
        analytics: analytics ?? this.analytics,
      );
}

class HotelPurchaseNotifier extends Notifier<HotelPurchaseState> {
  Future<void>? _inFlight;

  @override
  HotelPurchaseState build() => const HotelPurchaseState();

  Future<void> ensureLoaded() {
    if (state.initialized && !state.loading) return Future.value();
    return _inFlight ??= loadAll();
  }

  Future<void> loadAll() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      if (ctx.propertyId.isEmpty) {
        state = state.copyWith(loading: false, initialized: true);
        return;
      }
      final pid = ctx.propertyId;
      final results = await Future.wait([
        HotelPurchaseService.fetchVendors(pid),
        HotelPurchaseService.fetchRequisitions(pid),
        HotelPurchaseService.fetchOrders(pid),
        HotelPurchaseService.fetchGrns(pid),
        HotelPurchaseService.fetchInvoices(pid),
        HotelPurchaseService.fetchPayments(pid),
        HotelPurchaseService.fetchReturns(pid),
        HotelPurchaseService.fetchOutstanding(pid),
        HotelPurchaseService.fetchAnalytics(pid),
      ]);
      state = state.copyWith(
        loading: false,
        initialized: true,
        vendors: results[0] as List<PurchaseVendor>,
        requisitions: results[1] as List<PurchaseRequisition>,
        orders: results[2] as List<PurchaseOrder>,
        grns: results[3] as List<Map<String, dynamic>>,
        invoices: results[4] as List<PurchaseInvoice>,
        payments: results[5] as List<Map<String, dynamic>>,
        returns: results[6] as List<Map<String, dynamic>>,
        outstanding: results[7] as List<Map<String, dynamic>>,
        analytics: results[8] as PurchaseAnalyticsSummary,
      );
    } catch (e) {
      state = state.copyWith(loading: false, initialized: true, error: HotelPurchaseService.extractError(e));
    } finally {
      _inFlight = null;
    }
  }
}

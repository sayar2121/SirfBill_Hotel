import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/hotel_property_context_provider.dart';
import '../screens/inventory/models/hotel_inventory_models.dart';
import '../screens/inventory/services/hotel_inventory_service.dart';

class HotelInventoryState {
  final bool loading;
  final bool initialized;
  final String? error;
  final String? selectedBuildingId;
  final String? selectedStoreId;
  final String selectedCategory;
  final String searchQuery;
  final InventoryStats stats;
  final List<InventoryStore> stores;
  final List<InventoryUnit> units;
  final List<InventoryCategory> categories;
  final List<InventoryItem> items;
  final List<InventoryItem> lowStockAlerts;
  final List<Map<String, dynamic>> movements;
  final List<Map<String, dynamic>> transfers;
  final List<Map<String, dynamic>> adjustments;
  final List<Map<String, dynamic>> batches;
  final List<Map<String, dynamic>> wastage;
  final List<Map<String, dynamic>> audits;
  final InventoryValuationSummary valuation;
  final List<Map<String, dynamic>> consumption;

  const HotelInventoryState({
    this.loading = false,
    this.initialized = false,
    this.error,
    this.selectedBuildingId,
    this.selectedStoreId,
    this.selectedCategory = 'All',
    this.searchQuery = '',
    this.stats = const InventoryStats(),
    this.stores = const [],
    this.units = const [],
    this.categories = const [],
    this.items = const [],
    this.lowStockAlerts = const [],
    this.movements = const [],
    this.transfers = const [],
    this.adjustments = const [],
    this.batches = const [],
    this.wastage = const [],
    this.audits = const [],
    this.valuation = const InventoryValuationSummary(),
    this.consumption = const [],
  });

  HotelInventoryState copyWith({
    bool? loading,
    bool? initialized,
    String? error,
    bool clearError = false,
    String? selectedBuildingId,
    bool clearBuilding = false,
    String? selectedStoreId,
    bool clearStore = false,
    String? selectedCategory,
    String? searchQuery,
    InventoryStats? stats,
    List<InventoryStore>? stores,
    List<InventoryUnit>? units,
    List<InventoryCategory>? categories,
    List<InventoryItem>? items,
    List<InventoryItem>? lowStockAlerts,
    List<Map<String, dynamic>>? movements,
    List<Map<String, dynamic>>? transfers,
    List<Map<String, dynamic>>? adjustments,
    List<Map<String, dynamic>>? batches,
    List<Map<String, dynamic>>? wastage,
    List<Map<String, dynamic>>? audits,
    InventoryValuationSummary? valuation,
    List<Map<String, dynamic>>? consumption,
  }) =>
      HotelInventoryState(
        loading: loading ?? this.loading,
        initialized: initialized ?? this.initialized,
        error: clearError ? null : (error ?? this.error),
        selectedBuildingId: clearBuilding ? null : (selectedBuildingId ?? this.selectedBuildingId),
        selectedStoreId: clearStore ? null : (selectedStoreId ?? this.selectedStoreId),
        selectedCategory: selectedCategory ?? this.selectedCategory,
        searchQuery: searchQuery ?? this.searchQuery,
        stats: stats ?? this.stats,
        stores: stores ?? this.stores,
        units: units ?? this.units,
        categories: categories ?? this.categories,
        items: items ?? this.items,
        lowStockAlerts: lowStockAlerts ?? this.lowStockAlerts,
        movements: movements ?? this.movements,
        transfers: transfers ?? this.transfers,
        adjustments: adjustments ?? this.adjustments,
        batches: batches ?? this.batches,
        wastage: wastage ?? this.wastage,
        audits: audits ?? this.audits,
        valuation: valuation ?? this.valuation,
        consumption: consumption ?? this.consumption,
      );
}

class HotelInventoryNotifier extends Notifier<HotelInventoryState> {
  Future<void>? _inFlight;

  @override
  HotelInventoryState build() => const HotelInventoryState();

  Future<void> ensureLoaded() {
    if (state.initialized && !state.loading) return Future.value();
    return _inFlight ??= loadAll();
  }

  List<T> _dedupeBy<T>(List<T> items, String Function(T) keyOf) {
    final seen = <String>{};
    final out = <T>[];
    for (final item in items) {
      final k = keyOf(item).trim().toLowerCase();
      if (k.isNotEmpty && seen.add(k)) out.add(item);
    }
    return out;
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
      final bid = ctx.isBuildingRestricted ? ctx.lockedBuildingId : state.selectedBuildingId;
      final sid = state.selectedStoreId;
      final results = await Future.wait([
        HotelInventoryService.fetchStats(pid, buildingId: bid, storeId: sid),
        HotelInventoryService.fetchStores(pid, buildingId: bid),
        HotelInventoryService.fetchUnits(pid),
        HotelInventoryService.fetchCategories(pid),
        HotelInventoryService.fetchItems(pid, buildingId: bid, storeId: sid, category: state.selectedCategory, q: state.searchQuery),
        HotelInventoryService.fetchLowStockAlerts(pid, buildingId: bid, storeId: sid),
        HotelInventoryService.fetchMovements(pid, buildingId: bid, storeId: sid),
        HotelInventoryService.fetchTransfers(pid, buildingId: bid),
        HotelInventoryService.fetchAdjustments(pid, buildingId: bid),
        HotelInventoryService.fetchBatches(pid, buildingId: bid, storeId: sid),
        HotelInventoryService.fetchWastage(pid, buildingId: bid),
        HotelInventoryService.fetchAudits(pid, buildingId: bid),
        HotelInventoryService.fetchValuation(pid, buildingId: bid, storeId: sid),
        HotelInventoryService.fetchConsumption(pid, buildingId: bid, storeId: sid),
      ]);
      state = state.copyWith(
        loading: false,
        initialized: true,
        stats: results[0] as InventoryStats,
        stores: _dedupeBy(
          results[1] as List<InventoryStore>,
          (s) => '${s.buildingId ?? ''}|${s.name.trim().toLowerCase()}|${s.department.trim().toLowerCase()}',
        ),
        units: _dedupeBy(results[2] as List<InventoryUnit>, (u) => u.shortCode),
        categories: _dedupeBy(results[3] as List<InventoryCategory>, (c) => c.name),
        items: results[4] as List<InventoryItem>,
        lowStockAlerts: results[5] as List<InventoryItem>,
        movements: results[6] as List<Map<String, dynamic>>,
        transfers: results[7] as List<Map<String, dynamic>>,
        adjustments: results[8] as List<Map<String, dynamic>>,
        batches: results[9] as List<Map<String, dynamic>>,
        wastage: results[10] as List<Map<String, dynamic>>,
        audits: results[11] as List<Map<String, dynamic>>,
        valuation: results[12] as InventoryValuationSummary,
        consumption: results[13] as List<Map<String, dynamic>>,
      );
    } catch (e) {
      state = state.copyWith(loading: false, initialized: true, error: HotelInventoryService.extractError(e));
    } finally {
      _inFlight = null;
    }
  }

  void setBuilding(String? buildingId) {
    state = state.copyWith(selectedBuildingId: buildingId, clearBuilding: buildingId == null || buildingId.isEmpty, clearStore: true);
    loadAll();
  }

  void setStore(String? storeId) {
    state = state.copyWith(selectedStoreId: storeId, clearStore: storeId == null || storeId.isEmpty);
    loadAll();
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
    loadAll();
  }

  void setSearch(String q) {
    state = state.copyWith(searchQuery: q);
    loadAll();
  }
}

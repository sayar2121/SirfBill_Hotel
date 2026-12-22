import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/hotel_property_context_provider.dart';
import '../screens/front_desk/models/hotel_pricing_models.dart';
import '../screens/front_desk/services/hotel_pricing_service.dart';

class PricingRulesState {
  final bool loading;
  final bool initialized;
  final String? error;
  final List<HotelPricingRule> rules;
  final List<Map<String, dynamic>> categories;
  final List<HotelPricingHistoryItem> history;
  final String? previewCategoryId;
  final PricingCalculationPreview? previewResult;
  final bool loadingPreview;

  const PricingRulesState({
    this.loading = false,
    this.initialized = false,
    this.error,
    this.rules = const [],
    this.categories = const [],
    this.history = const [],
    this.previewCategoryId,
    this.previewResult,
    this.loadingPreview = false,
  });

  PricingRulesState copyWith({
    bool? loading,
    bool? initialized,
    String? error,
    bool clearError = false,
    List<HotelPricingRule>? rules,
    List<Map<String, dynamic>>? categories,
    List<HotelPricingHistoryItem>? history,
    String? previewCategoryId,
    PricingCalculationPreview? previewResult,
    bool? loadingPreview,
  }) {
    return PricingRulesState(
      loading: loading ?? this.loading,
      initialized: initialized ?? this.initialized,
      error: clearError ? null : (error ?? this.error),
      rules: rules ?? this.rules,
      categories: categories ?? this.categories,
      history: history ?? this.history,
      previewCategoryId: previewCategoryId ?? this.previewCategoryId,
      previewResult: previewResult ?? this.previewResult,
      loadingPreview: loadingPreview ?? this.loadingPreview,
    );
  }
}

class PricingRulesNotifier extends Notifier<PricingRulesState> {
  @override
  PricingRulesState build() => const PricingRulesState();

  Future<void> ensureLoaded() {
    if (state.initialized && !state.loading) return Future.value();
    return loadAll();
  }

  Future<void> loadAll({DateTime? previewDate}) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      if (ctx.propertyId.isEmpty) {
        state = state.copyWith(loading: false, initialized: true);
        return;
      }
      final bldIds = ctx.buildings.map((b) => b['id']?.toString() ?? '').where((id) => id.isNotEmpty).toList();
      final results = await Future.wait([
        HotelPricingService.fetchPricingRules(propertyId: ctx.propertyId),
        HotelPricingService.fetchRoomCategories(propertyId: ctx.propertyId),
        HotelPricingService.fetchPricingHistory(propertyId: ctx.propertyId),
        ...bldIds.map((bId) => HotelPricingService.fetchRoomCategories(propertyId: ctx.propertyId, buildingId: bId)),
      ]);
      final seenIds = <String>{};
      final mergedCats = <Map<String, dynamic>>[];
      for (final list in [
        results[1] as List<Map<String, dynamic>>,
        for (var i = 3; i < results.length; i++) results[i] as List<Map<String, dynamic>>,
      ]) {
        for (final c in list) {
          final id = c['id']?.toString() ?? '';
          if (id.isNotEmpty && seenIds.add(id)) mergedCats.add(c);
        }
      }
      final catId = state.previewCategoryId ?? (mergedCats.isNotEmpty ? mergedCats.first['id']?.toString() : null);
      state = state.copyWith(
        loading: false,
        initialized: true,
        rules: results[0] as List<HotelPricingRule>,
        categories: mergedCats,
        history: results[2] as List<HotelPricingHistoryItem>,
        previewCategoryId: catId,
      );
      if (catId != null) await runPreview(categoryId: catId, date: previewDate ?? DateTime.now());
    } catch (e) {
      state = state.copyWith(loading: false, initialized: true, error: HotelPricingService.extractErrorMessage(e));
    }
  }

  Future<void> runPreview({String? categoryId, required DateTime date}) async {
    final ctx = ref.read(hotelPropertyContextProvider);
    final catId = categoryId ?? state.previewCategoryId;
    if (ctx.propertyId.isEmpty || catId == null) return;
    String fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    state = state.copyWith(previewCategoryId: catId, loadingPreview: true);
    try {
      final res = await HotelPricingService.calculateEffectiveRate(
        propertyId: ctx.propertyId,
        categoryId: catId,
        checkInDate: fmt(date),
        checkOutDate: fmt(date.add(const Duration(days: 1))),
      );
      state = state.copyWith(previewResult: res, loadingPreview: false);
    } catch (_) {
      state = state.copyWith(loadingPreview: false);
    }
  }

  Future<void> toggleRule(String id) async {
    await HotelPricingService.togglePricingRule(id);
    await loadAll();
  }

  Future<void> deleteRule(String id) async {
    await HotelPricingService.deletePricingRule(id);
    await loadAll();
  }
}

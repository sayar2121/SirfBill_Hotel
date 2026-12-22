import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/hotel_property_context_provider.dart';
import '../screens/front_desk/models/guest_crm_models.dart';
import '../screens/front_desk/services/guest_crm_service.dart';

class GuestCrmState {
  final bool loading;
  final bool loadingDetail;
  final bool initialized;
  final String? error;
  final GuestCrmStats stats;
  final List<GuestCrmProfile> guests;
  final GuestCrmProfile? selectedDetail;
  final String search;
  final String categoryFilter;

  const GuestCrmState({
    this.loading = false,
    this.loadingDetail = false,
    this.initialized = false,
    this.error,
    this.stats = const GuestCrmStats(),
    this.guests = const [],
    this.selectedDetail,
    this.search = '',
    this.categoryFilter = 'All',
  });

  GuestCrmState copyWith({
    bool? loading,
    bool? loadingDetail,
    bool? initialized,
    String? error,
    bool clearError = false,
    GuestCrmStats? stats,
    List<GuestCrmProfile>? guests,
    GuestCrmProfile? selectedDetail,
    bool clearSelected = false,
    String? search,
    String? categoryFilter,
  }) {
    return GuestCrmState(
      loading: loading ?? this.loading,
      loadingDetail: loadingDetail ?? this.loadingDetail,
      initialized: initialized ?? this.initialized,
      error: clearError ? null : (error ?? this.error),
      stats: stats ?? this.stats,
      guests: guests ?? this.guests,
      selectedDetail: clearSelected ? null : (selectedDetail ?? this.selectedDetail),
      search: search ?? this.search,
      categoryFilter: categoryFilter ?? this.categoryFilter,
    );
  }
}

class GuestCrmNotifier extends Notifier<GuestCrmState> {
  @override
  GuestCrmState build() => const GuestCrmState();

  Future<void> ensureLoaded() {
    if (state.initialized && !state.loading) return Future.value();
    return loadAll();
  }

  Future<void> loadAll() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final ctx = await ref.read(hotelPropertyContextProvider.notifier).ensureLoaded();
      if (ctx.propertyId.isEmpty) {
        state = state.copyWith(loading: false, initialized: true);
        return;
      }
      final results = await Future.wait([
        GuestCrmService.fetchStats(ctx.propertyId),
        GuestCrmService.fetchGuests(
          propertyId: ctx.propertyId,
          q: state.search,
          category: state.categoryFilter,
        ),
      ]);
      final list = results[1] as List<GuestCrmProfile>;
      state = state.copyWith(
        loading: false,
        initialized: true,
        stats: results[0] as GuestCrmStats,
        guests: list,
      );
      if (list.isNotEmpty) {
        final keepId = state.selectedDetail?.id;
        final target = list.where((g) => g.id == keepId).firstOrNull ?? list.first;
        await selectGuest(target);
      } else {
        state = state.copyWith(clearSelected: true);
      }
    } catch (e) {
      state = state.copyWith(
        loading: false,
        initialized: true,
        error: GuestCrmService.extractErrorMessage(e),
      );
    }
  }

  Future<void> selectGuest(GuestCrmProfile summary) async {
    state = state.copyWith(selectedDetail: summary, loadingDetail: true);
    try {
      final full = await GuestCrmService.fetchGuestDetail(summary.id);
      state = state.copyWith(selectedDetail: full, loadingDetail: false);
    } catch (_) {
      state = state.copyWith(loadingDetail: false);
    }
  }

  void setSearch(String q) {
    state = state.copyWith(search: q);
    loadAll();
  }

  void setCategory(String cat) {
    state = state.copyWith(categoryFilter: cat);
    loadAll();
  }

  void setSelected(GuestCrmProfile updated) {
    state = state.copyWith(selectedDetail: updated);
    loadAll();
  }

  Future<void> deleteGuest(String guestId) async {
    await GuestCrmService.deleteGuest(guestId);
    state = state.copyWith(clearSelected: true);
    await loadAll();
  }
}

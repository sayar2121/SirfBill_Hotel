import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/hotel_property_context_provider.dart';
import '../screens/banquet/models/banquet_models.dart';
import '../screens/banquet/services/banquet_service.dart';

class BanquetState {
  final bool loading;
  final bool initialized;
  final String? error;
  final BanquetStats stats;
  final List<BanquetHall> halls;
  final List<BanquetPackage> packages;
  final List<BanquetBooking> bookings;
  final String? selectedBuildingId;
  final String eventFilter;
  final String statusFilter;
  final String search;
  final Map<String, String> hallCleaningStages;
  final Map<String, String> hallAssignedStaff;
  final Map<String, String> hallCleaningTypes;

  const BanquetState({
    this.loading = false,
    this.initialized = false,
    this.error,
    this.stats = const BanquetStats(),
    this.halls = const [],
    this.packages = const [],
    this.bookings = const [],
    this.selectedBuildingId,
    this.eventFilter = 'All',
    this.statusFilter = 'All',
    this.search = '',
    this.hallCleaningStages = const {},
    this.hallAssignedStaff = const {},
    this.hallCleaningTypes = const {},
  });

  String effectiveHallStatus(BanquetHall h) {
    final stage = hallCleaningStages[h.id];
    if (stage != null && stage.isNotEmpty) return stage;
    final st = h.status.toLowerCase();
    if ((st == 'available' || st == 'clean') && h.nextBookingDate != null && h.nextBookingDate!.isNotEmpty) {
      return 'Reserved';
    }
    return h.status;
  }

  BanquetState copyWith({
    bool? loading,
    bool? initialized,
    String? error,
    bool clearError = false,
    BanquetStats? stats,
    List<BanquetHall>? halls,
    List<BanquetPackage>? packages,
    List<BanquetBooking>? bookings,
    String? selectedBuildingId,
    bool clearBuilding = false,
    String? eventFilter,
    String? statusFilter,
    String? search,
    Map<String, String>? hallCleaningStages,
    Map<String, String>? hallAssignedStaff,
    Map<String, String>? hallCleaningTypes,
  }) {
    return BanquetState(
      loading: loading ?? this.loading,
      initialized: initialized ?? this.initialized,
      error: clearError ? null : (error ?? this.error),
      stats: stats ?? this.stats,
      halls: halls ?? this.halls,
      packages: packages ?? this.packages,
      bookings: bookings ?? this.bookings,
      selectedBuildingId: clearBuilding ? null : (selectedBuildingId ?? this.selectedBuildingId),
      eventFilter: eventFilter ?? this.eventFilter,
      statusFilter: statusFilter ?? this.statusFilter,
      search: search ?? this.search,
      hallCleaningStages: hallCleaningStages ?? this.hallCleaningStages,
      hallAssignedStaff: hallAssignedStaff ?? this.hallAssignedStaff,
      hallCleaningTypes: hallCleaningTypes ?? this.hallCleaningTypes,
    );
  }
}

class BanquetNotifier extends Notifier<BanquetState> {
  Future<void>? _inFlight;

  @override
  BanquetState build() => const BanquetState();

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
      final bid = ctx.isBuildingRestricted ? ctx.lockedBuildingId : state.selectedBuildingId;
      final results = await Future.wait([
        BanquetService.fetchStats(propertyId: ctx.propertyId, buildingId: bid),
        BanquetService.fetchBookings(
          propertyId: ctx.propertyId,
          buildingId: bid,
          eventType: state.eventFilter,
          status: state.statusFilter,
          q: state.search,
        ),
        BanquetService.fetchHalls(propertyId: ctx.propertyId, buildingId: bid),
        BanquetService.fetchPackages(propertyId: ctx.propertyId),
      ]);
      final bookingPage = results[1] as ({int total, List<BanquetBooking> bookings});
      state = state.copyWith(
        loading: false,
        initialized: true,
        stats: results[0] as BanquetStats,
        bookings: bookingPage.bookings,
        halls: results[2] as List<BanquetHall>,
        packages: results[3] as List<BanquetPackage>,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        initialized: true,
        error: BanquetService.extractErrorMessage(e),
      );
    } finally {
      _inFlight = null;
    }
  }

  void setBuilding(String? buildingId) {
    state = state.copyWith(selectedBuildingId: buildingId, clearBuilding: buildingId == null);
    loadAll();
  }

  void setEventFilter(String filter) {
    state = state.copyWith(eventFilter: filter);
    loadAll();
  }

  void setStatusFilter(String status) {
    state = state.copyWith(statusFilter: status);
    loadAll();
  }

  void setSearch(String q) {
    state = state.copyWith(search: q);
    loadAll();
  }

  Future<void> setHallCleaningStage(
    String hallId,
    String nextStage, {
    String? staff,
    String? cleaningType,
  }) async {
    final nextStages = Map<String, String>.from(state.hallCleaningStages);
    final nextStaff = Map<String, String>.from(state.hallAssignedStaff);
    final nextTypes = Map<String, String>.from(state.hallCleaningTypes);

    if (staff != null && staff.isNotEmpty) nextStaff[hallId] = staff;
    if (cleaningType != null && cleaningType.isNotEmpty) nextTypes[hallId] = cleaningType;

    if (nextStage == 'Available') {
      nextStages.remove(hallId);
      nextStaff.remove(hallId);
    } else {
      nextStages[hallId] = nextStage;
    }

    state = state.copyWith(
      hallCleaningStages: nextStages,
      hallAssignedStaff: nextStaff,
      hallCleaningTypes: nextTypes,
    );

    try {
      await BanquetService.updateHallStatus(hallId, nextStage);
      if (nextStage == 'Available' || nextStage == 'Clean' || nextStage == 'Dirty') {
        await loadAll();
      }
    } catch (_) {
      // Keep local stage if backend only accepts final Available status.
      if (nextStage == 'Available') rethrow;
    }
  }
}

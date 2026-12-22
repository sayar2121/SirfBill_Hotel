import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../screens/admin/services/hotel_building_service.dart';

class HotelPropertyContextState {
  final bool loading;
  final bool initialized;
  final String propertyId;
  final String propertyName;
  final List<Map<String, dynamic>> buildings;
  final List<Map<String, dynamic>> rooms;
  final String? error;

  const HotelPropertyContextState({
    this.loading = false,
    this.initialized = false,
    this.propertyId = '',
    this.propertyName = '',
    this.buildings = const [],
    this.rooms = const [],
    this.error,
  });

  HotelPropertyContextState copyWith({
    bool? loading,
    bool? initialized,
    String? propertyId,
    String? propertyName,
    List<Map<String, dynamic>>? buildings,
    List<Map<String, dynamic>>? rooms,
    String? error,
    bool clearError = false,
  }) {
    return HotelPropertyContextState(
      loading: loading ?? this.loading,
      initialized: initialized ?? this.initialized,
      propertyId: propertyId ?? this.propertyId,
      propertyName: propertyName ?? this.propertyName,
      buildings: buildings ?? this.buildings,
      rooms: rooms ?? this.rooms,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class HotelPropertyContextNotifier extends Notifier<HotelPropertyContextState> {
  Future<HotelPropertyContextState>? _inFlight;

  @override
  HotelPropertyContextState build() => const HotelPropertyContextState();

  Future<HotelPropertyContextState> ensureLoaded() {
    if (state.initialized && state.propertyId.isNotEmpty) {
      return Future.value(state);
    }
    return _inFlight ??= _fetch();
  }

  Future<HotelPropertyContextState> refresh() {
    return _inFlight ??= _fetch();
  }

  void reset() {
    _inFlight = null;
    state = const HotelPropertyContextState();
  }

  Future<HotelPropertyContextState> _fetch() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final propId = await HotelBuildingService.resolveDefaultPropertyId();
      final full = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propId);
      final resolvedId = full?.propertyId ?? propId;
      final propMap = full?.data['property'];
      final propName = propMap is Map ? (propMap['name']?.toString() ?? '') : '';
      final rawBlds = full?.data['buildings'];
      final buildings = rawBlds is List
          ? rawBlds.whereType<Map>().map((b) => Map<String, dynamic>.from(b)).toList()
          : const <Map<String, dynamic>>[];
      final rawRooms = full?.data['rooms'];
      final rooms = rawRooms is List
          ? rawRooms.whereType<Map>().map((r) => Map<String, dynamic>.from(r)).toList()
          : const <Map<String, dynamic>>[];

      state = HotelPropertyContextState(
        loading: false,
        initialized: true,
        propertyId: resolvedId,
        propertyName: propName,
        buildings: buildings,
        rooms: rooms,
      );
      return state;
    } catch (e) {
      state = state.copyWith(
        loading: false,
        initialized: true,
        error: HotelBuildingService.extractErrorMessage(e),
      );
      return state;
    } finally {
      _inFlight = null;
    }
  }
}

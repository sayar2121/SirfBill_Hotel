import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../screens/front_desk/models/hotel_floor_model.dart';
import '../../screens/front_desk/models/hotel_room_model.dart';
import '../../screens/front_desk/services/hotel_floor_room_service.dart';
import '../../screens/front_desk/services/hotel_floor_service.dart';
import '../../screens/front_desk/services/hotel_rooms_service.dart';
import '../../screens/admin/models/hotel_building_model.dart';

class FloorRoomManagementState {
  final bool isLoading;
  final bool isLoadingFloors;
  final String? errorMessage;
  final String propertyId;
  final String propertyName;
  final String tenantId;
  final List<HotelBuilding> buildings;
  final List<HotelFloorItem> floors;
  final List<RoomCategoryOption> categories;
  final List<HotelRoomItem> rooms;
  final HotelBuilding? selectedBuilding;
  final String searchQuery;
  final String statusFilter;
  final String selectedFloorId;

  const FloorRoomManagementState({
    this.isLoading = true,
    this.isLoadingFloors = false,
    this.errorMessage,
    this.propertyId = '',
    this.propertyName = '',
    this.tenantId = '',
    this.buildings = const [],
    this.floors = const [],
    this.categories = const [],
    this.rooms = const [],
    this.selectedBuilding,
    this.searchQuery = '',
    this.statusFilter = 'All',
    this.selectedFloorId = 'ALL',
  });

  FloorRoomManagementState copyWith({
    bool? isLoading,
    bool? isLoadingFloors,
    String? errorMessage,
    String? propertyId,
    String? propertyName,
    String? tenantId,
    List<HotelBuilding>? buildings,
    List<HotelFloorItem>? floors,
    List<RoomCategoryOption>? categories,
    List<HotelRoomItem>? rooms,
    HotelBuilding? selectedBuilding,
    String? searchQuery,
    String? statusFilter,
    String? selectedFloorId,
    bool clearSelectedBuilding = false,
    bool clearError = false,
  }) {
    return FloorRoomManagementState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingFloors: isLoadingFloors ?? this.isLoadingFloors,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      propertyId: propertyId ?? this.propertyId,
      propertyName: propertyName ?? this.propertyName,
      tenantId: tenantId ?? this.tenantId,
      buildings: buildings ?? this.buildings,
      floors: floors ?? this.floors,
      categories: categories ?? this.categories,
      rooms: rooms ?? this.rooms,
      selectedBuilding: clearSelectedBuilding ? null : (selectedBuilding ?? this.selectedBuilding),
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      selectedFloorId: selectedFloorId ?? this.selectedFloorId,
    );
  }

  List<HotelFloorItem> get filteredFloors {
    final q = searchQuery.trim().toLowerCase();
    return floors.where((f) {
      final matchesStatus = switch (statusFilter) {
        'Active' => f.isActive,
        'Inactive' => !f.isActive,
        _ => true,
      };
      if (!matchesStatus) return false;
      if (selectedFloorId != 'ALL' && f.id != selectedFloorId) return false;
      if (q.isEmpty) return true;
      return f.name.toLowerCase().contains(q) ||
          '${f.floorNumber}'.contains(q) ||
          f.description.toLowerCase().contains(q);
    }).toList();
  }

  List<HotelRoomItem> roomsForFloor(String floorId) {
    return rooms.where((r) => r.floorId == floorId).toList();
  }

  List<FloorRoomSummary> floorRoomSummaries(String floorId) {
    return roomsForFloor(floorId).map((r) => FloorRoomSummary(
      id: r.id,
      roomNumber: r.roomNumber,
      categoryId: r.categoryId,
      status: r.status,
      isActive: r.status.toLowerCase() != 'maintenance' && r.status.toLowerCase() != 'dirty',
    )).toList();
  }

  String get buildingLabel => selectedBuilding != null
      ? '${selectedBuilding!.name} (${selectedBuilding!.code})'
      : 'No Building';

  int get activeFloors => floors.where((f) => f.isActive).length;
  int get totalRooms => rooms.length;
  int get availableCount => rooms.where((r) => ['available', 'clean', 'inspected'].contains(r.status.toLowerCase())).length;
  int get occupiedCount => rooms.where((r) => r.status.toLowerCase() == 'occupied').length;
  int get attentionCount => rooms.where((r) => ['dirty', 'maintenance'].contains(r.status.toLowerCase())).length;
  int get nextSuggestedFloorNumber {
    if (floors.isEmpty) return 1;
    final maxNum = floors.map((f) => f.floorNumber).reduce((a, b) => a > b ? a : b);
    return maxNum + 1;
  }
}

class FloorRoomManagementNotifier extends Notifier<FloorRoomManagementState> {
  @override
  FloorRoomManagementState build() {
    Future.microtask(loadInitial);
    return const FloorRoomManagementState(isLoading: true);
  }

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final workspace = await HotelRoomsService.loadWorkspace();

      debugPrint('[FloorRoomManagement] loadWorkspace result:');
      debugPrint('  propertyId: ${workspace.propertyId}');
      debugPrint('  propertyName: ${workspace.propertyName}');
      debugPrint('  tenantId: ${workspace.tenantId}');
      debugPrint('  buildings count: ${workspace.buildings.length}');
      debugPrint('  floors count: ${workspace.floors.length}');
      debugPrint('  categories count: ${workspace.categories.length}');
      debugPrint('  rooms count: ${workspace.rooms.length}');
      for (final f in workspace.floors) {
        debugPrint('  Floor: id=${f.id}, name=${f.name}, floorNumber=${f.floorNumber}, buildingId=${f.buildingId}, roomsCount=${f.roomsCount}');
      }

      HotelBuilding? selectedBuilding;
      if (workspace.buildings.isNotEmpty) {
        final main = workspace.buildings.where((b) => b.isMain).firstOrNull;
        selectedBuilding = main ?? workspace.buildings.first;
        debugPrint('[FloorRoomManagement] Selected building: ${selectedBuilding?.name} (${selectedBuilding?.id})');
      }

      state = state.copyWith(
        isLoading: false,
        propertyId: workspace.propertyId,
        propertyName: workspace.propertyName,
        tenantId: workspace.tenantId,
        buildings: workspace.buildings,
        floors: workspace.floors,
        categories: workspace.categories,
        rooms: workspace.rooms,
        selectedBuilding: selectedBuilding,
      );
    } catch (e, stack) {
      debugPrint('[FloorRoomManagement] loadInitial error: $e');
      debugPrint('$stack');
      state = state.copyWith(
        isLoading: false,
        errorMessage: HotelFloorService.extractErrorMessage(e),
      );
    }
  }

  Future<void> loadFloorsForBuilding(HotelBuilding building) async {
    state = state.copyWith(isLoadingFloors: true, clearError: true);
    try {
      debugPrint('[FloorRoomManagement] loadFloorsForBuilding: buildingId=${building.id}, buildingName=${building.name}');
      final res = await HotelFloorService.fetchFloorsWithRooms(
        buildingId: building.id,
        fallbackPropertyId: state.propertyId,
        fallbackTenantId: state.tenantId,
      );

      debugPrint('[FloorRoomManagement] fetchFloorsWithRooms result:');
      debugPrint('  buildingId: ${res.buildingId}');
      debugPrint('  buildingName: ${res.buildingName}');
      debugPrint('  totalFloors: ${res.totalFloors}');
      debugPrint('  floors count: ${res.floors.length}');
      for (final f in res.floors) {
        debugPrint('  Floor: id=${f.id}, name=${f.name}, floorNumber=${f.floorNumber}, buildingId=${f.buildingId}, roomsCount=${f.roomsCount}');
      }

      final newFloors = res.floors;
      // Merge with existing floors for other buildings
      final otherFloors = state.floors.where((f) => f.buildingId != building.id).toList();
      final mergedFloors = [...otherFloors, ...newFloors]..sort((a, b) => a.floorNumber.compareTo(b.floorNumber));

      state = state.copyWith(
        isLoadingFloors: false,
        floors: mergedFloors,
        selectedBuilding: building,
        selectedFloorId: 'ALL',
      );
    } catch (e, stack) {
      debugPrint('[FloorRoomManagement] loadFloorsForBuilding error: $e');
      debugPrint('$stack');
      state = state.copyWith(
        isLoadingFloors: false,
        errorMessage: HotelFloorService.extractErrorMessage(e),
      );
    }
  }

  void onBuildingChanged(HotelBuilding? building) {
    if (building == null || building.id == state.selectedBuilding?.id) return;
    loadFloorsForBuilding(building);
  }

  Future<void> addFloor(HotelBuilding building, HotelFloorItem floor) async {
    try {
      await HotelFloorService.createFloor(
        tenantId: state.tenantId,
        propertyId: state.propertyId,
        buildingId: building.id,
        buildingName: building.name,
        floorNumber: floor.floorNumber,
        name: floor.name,
        description: floor.description,
      );
      await loadFloorsForBuilding(building);
    } catch (e) {
      state = state.copyWith(errorMessage: HotelFloorService.extractErrorMessage(e));
      rethrow;
    }
  }

  Future<void> updateFloor(HotelBuilding building, HotelFloorItem floor) async {
    try {
      await HotelFloorService.updateFloor(
        floorId: floor.id,
        name: floor.name,
        description: floor.description,
        isActive: floor.isActive,
      );
      await loadFloorsForBuilding(building);
    } catch (e) {
      state = state.copyWith(errorMessage: HotelFloorService.extractErrorMessage(e));
      rethrow;
    }
  }

  Future<void> deleteFloor(HotelFloorItem floor) async {
    try {
      await HotelFloorService.deleteFloor(floor.id);
      state = state.copyWith(
        floors: state.floors.where((f) => f.id != floor.id).toList(),
        rooms: state.rooms.where((r) => r.floorId != floor.id).toList(),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: HotelFloorService.extractErrorMessage(e));
      rethrow;
    }
  }

  Future<void> toggleFloorActive(HotelFloorItem floor, bool active) async {
    try {
      final updated = await HotelFloorService.updateFloor(floorId: floor.id, isActive: active);
      state = state.copyWith(
        floors: state.floors.map((f) => f.id == floor.id ? f.mergeFromFloorResponse(updated) : f).toList(),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: HotelFloorService.extractErrorMessage(e));
      rethrow;
    }
  }

  Future<void> refreshFloor(HotelFloorItem floor) async {
    try {
      final updated = await HotelFloorRoomService.fetchFloorById(floor.id);
      state = state.copyWith(
        floors: state.floors.map((f) => f.id == floor.id ? f.mergeFromFloorResponse(updated) : f).toList(),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: HotelFloorService.extractErrorMessage(e));
      rethrow;
    }
  }

  Future<void> addRoom(HotelFloorItem floor, Map<String, dynamic> roomData) async {
    try {
      await HotelFloorRoomService.createRoomOnFloor(
        floor: floor,
        categoryId: roomData['categoryId'] as String,
        roomNumber: roomData['roomNumber'] as String,
        bedConfig: roomData['bedConfig'] as String? ?? 'Queen',
        amenities: roomData['amenities'] as List<String>? ?? [],
      );
      await loadInitial();
    } catch (e) {
      state = state.copyWith(errorMessage: HotelFloorService.extractErrorMessage(e));
      rethrow;
    }
  }

  Future<void> updateRoom(HotelRoomItem room) async {
    try {
      // Room updates are handled via the room drawer
      state = state.copyWith(
        rooms: state.rooms.map((r) => r.id == room.id ? room : r).toList(),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: HotelFloorService.extractErrorMessage(e));
      rethrow;
    }
  }

  Future<void> deleteRoom(String roomId) async {
    try {
      // Room deletion would need an API endpoint
      state = state.copyWith(
        rooms: state.rooms.where((r) => r.id != roomId).toList(),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: HotelFloorService.extractErrorMessage(e));
      rethrow;
    }
  }

  Future<void> refreshRooms() async {
    await loadInitial();
  }

  void setSearchQuery(String query) => state = state.copyWith(searchQuery: query);
  void setStatusFilter(String filter) => state = state.copyWith(statusFilter: filter);
  void setSelectedFloorId(String floorId) => state = state.copyWith(selectedFloorId: floorId);
  void clearError() => state = state.copyWith(clearError: true);
}

final floorRoomManagementProvider = NotifierProvider<FloorRoomManagementNotifier, FloorRoomManagementState>(
  FloorRoomManagementNotifier.new,
);
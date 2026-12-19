import 'dart:convert';

List<String> _parseStringListField(dynamic raw) {
  if (raw is List) {
    return raw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
  }
  if (raw is String && raw.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
      }
    } catch (_) {}
  }
  return const [];
}

class FloorRoomSummary {
  final String id;
  final String roomNumber;
  final String categoryId;
  final String status;
  final bool isActive;
  final String? bedConfig;
  final List<String> photos;
  final List<String> amenities;

  const FloorRoomSummary({
    required this.id,
    required this.roomNumber,
    required this.categoryId,
    required this.status,
    required this.isActive,
    this.bedConfig,
    this.photos = const [],
    this.amenities = const [],
  });

  factory FloorRoomSummary.fromJson(Map<String, dynamic> json) {
    return FloorRoomSummary(
      id: json['id']?.toString() ?? '',
      roomNumber: json['room_number']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Available',
      isActive: json['is_active'] != false,
      bedConfig: json['bed_config']?.toString(),
      photos: _parseStringListField(json['photos']),
      amenities: _parseStringListField(json['amenities']),
    );
  }
}

class HotelFloorItem {
  final String id;
  final String tenantId;
  final String propertyId;
  final String buildingId;
  final String buildingName;
  final int floorNumber;
  final String name;
  final String description;
  final bool isActive;
  final int roomsCount;
  final List<FloorRoomSummary> rooms;
  final String? createdAt;
  final String? updatedAt;

  const HotelFloorItem({
    required this.id,
    this.tenantId = '',
    this.propertyId = '',
    required this.buildingId,
    this.buildingName = '',
    required this.floorNumber,
    required this.name,
    this.description = '',
    this.isActive = true,
    this.roomsCount = 0,
    this.rooms = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory HotelFloorItem.fromJson(
    Map<String, dynamic> json, {
    String fallbackBuildingId = '',
    String fallbackBuildingName = '',
    String fallbackPropertyId = '',
    String fallbackTenantId = '',
  }) {
    final rawRooms = json['rooms'];
    final parsedRooms = rawRooms is List
        ? rawRooms.whereType<Map<String, dynamic>>().map(FloorRoomSummary.fromJson).toList()
        : const <FloorRoomSummary>[];
    final parsedCount = (json['rooms_count'] as num?)?.toInt() ?? parsedRooms.length;

    return HotelFloorItem(
      id: json['id']?.toString() ?? '',
      tenantId: json['tenant_id']?.toString() ?? fallbackTenantId,
      propertyId: json['property_id']?.toString() ?? fallbackPropertyId,
      buildingId: json['building_id']?.toString() ?? fallbackBuildingId,
      buildingName: json['building_name']?.toString() ?? fallbackBuildingName,
      floorNumber: (json['floor_number'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isActive: json['is_active'] != false,
      roomsCount: parsedCount,
      rooms: parsedRooms,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  HotelFloorItem mergeFromFloorResponse(HotelFloorItem updated) {
    return HotelFloorItem(
      id: updated.id.isNotEmpty ? updated.id : id,
      tenantId: updated.tenantId.isNotEmpty ? updated.tenantId : tenantId,
      propertyId: updated.propertyId.isNotEmpty ? updated.propertyId : propertyId,
      buildingId: updated.buildingId.isNotEmpty ? updated.buildingId : buildingId,
      buildingName: buildingName.isNotEmpty ? buildingName : updated.buildingName,
      floorNumber: updated.floorNumber,
      name: updated.name,
      description: updated.description,
      isActive: updated.isActive,
      roomsCount: roomsCount,
      rooms: rooms,
      createdAt: updated.createdAt ?? createdAt,
      updatedAt: updated.updatedAt ?? updatedAt,
    );
  }
}

class BuildingFloorsResult {
  final String buildingId;
  final String buildingName;
  final int totalFloors;
  final List<HotelFloorItem> floors;

  const BuildingFloorsResult({
    required this.buildingId,
    required this.buildingName,
    required this.totalFloors,
    required this.floors,
  });

  factory BuildingFloorsResult.fromJson(
    Map<String, dynamic> json, {
    String fallbackPropertyId = '',
    String fallbackTenantId = '',
  }) {
    final buildingId = json['building_id']?.toString() ?? '';
    final buildingName = json['building_name']?.toString() ?? '';
    final rawFloors = json['floors'];
    final floors = rawFloors is List
        ? rawFloors
            .whereType<Map<String, dynamic>>()
            .map(
              (f) => HotelFloorItem.fromJson(
                f,
                fallbackBuildingId: buildingId,
                fallbackBuildingName: buildingName,
                fallbackPropertyId: fallbackPropertyId,
                fallbackTenantId: fallbackTenantId,
              ),
            )
            .toList()
        : <HotelFloorItem>[];
    floors.sort((a, b) => a.floorNumber.compareTo(b.floorNumber));

    return BuildingFloorsResult(
      buildingId: buildingId,
      buildingName: buildingName,
      totalFloors: (json['total_floors'] as num?)?.toInt() ?? floors.length,
      floors: floors,
    );
  }
}

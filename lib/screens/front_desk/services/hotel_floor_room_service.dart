import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/hotel_floor_model.dart';
import 'hotel_floor_service.dart';

const List<String> hotelRoomStatuses = [
  'Available',
  'Clean',
  'Inspected',
  'Occupied',
  'Dirty',
  'Maintenance',
];

class RoomCategoryOption {
  final String id;
  final String name;

  const RoomCategoryOption({required this.id, required this.name});

  factory RoomCategoryOption.fromJson(Map<String, dynamic> json) {
    return RoomCategoryOption(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unnamed Category',
    );
  }
}

class ActiveStaySummary {
  final String roomNumber;
  final String reservationId;
  final String bookingCode;
  final String folioId;
  final String guestName;
  final String status;

  const ActiveStaySummary({
    required this.roomNumber,
    required this.reservationId,
    required this.bookingCode,
    required this.folioId,
    required this.guestName,
    required this.status,
  });

  factory ActiveStaySummary.fromJson(Map<String, dynamic> json) {
    return ActiveStaySummary(
      roomNumber: json['room_number']?.toString() ?? '',
      reservationId: json['reservation_id']?.toString() ?? '',
      bookingCode: json['booking_code']?.toString() ?? '',
      folioId: json['folio_id']?.toString() ?? '',
      guestName: json['guest_name']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

class HotelFloorRoomService {
  static final Dio _dio = ApiClient().dio;

  /// GET /api/hotel/floors/{floor_id}
  static Future<HotelFloorItem> fetchFloorById(String floorId) async {
    final res = await _dio.get('/api/hotel/floors/$floorId');
    if (res.data is Map<String, dynamic>) {
      return HotelFloorItem.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response format from get floor endpoint');
  }

  /// GET /api/hotel/room-categories?property_id={property_id}&building_id={building_id}
  /// Falls back to property-level categories (without `building_id`) when the
  /// building-specific query returns an empty list.
  static Future<List<RoomCategoryOption>> fetchRoomCategories({
    required String propertyId,
    String? buildingId,
  }) async {
    Future<List<RoomCategoryOption>> load({String? filterBuildingId}) async {
      final query = <String, dynamic>{
        'property_id': propertyId,
        if (filterBuildingId != null && filterBuildingId.trim().isNotEmpty)
          'building_id': filterBuildingId.trim(),
      };
      final res = await _dio.get('/api/hotel/room-categories', queryParameters: query);
      final data = res.data;
      final list = data is List
          ? data
          : (data is Map ? (data['categories'] ?? data['items'] ?? data['data']) : null);
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(RoomCategoryOption.fromJson)
            .where((c) => c.id.isNotEmpty)
            .toList();
      }
      return const [];
    }

    final buildingCats = await load(filterBuildingId: buildingId);
    if (buildingCats.isNotEmpty || buildingId == null || buildingId.trim().isEmpty) {
      return buildingCats;
    }
    return load();
  }

  /// POST /api/hotel/rooms (201 Created, multipart/form-data)
  static Future<Map<String, dynamic>> createRoomOnFloor({
    required HotelFloorItem floor,
    required String categoryId,
    required String roomNumber,
    String bedConfig = 'Queen',
    List<String> amenities = const [],
    List<({Uint8List bytes, String fileName})> photos = const [],
  }) async {
    final effectiveTenantId = await HotelFloorService.resolveTenantId(
      preferredTenantId: floor.tenantId,
      buildingId: floor.buildingId,
    );
    final formMap = <String, dynamic>{
      if (effectiveTenantId.isNotEmpty) 'tenant_id': effectiveTenantId,
      'property_id': floor.propertyId,
      'building_id': floor.buildingId,
      'floor_id': floor.id,
      'floor_number': floor.floorNumber,
      'category_id': categoryId,
      'room_number': roomNumber.trim(),
      'bed_config': bedConfig.trim().isNotEmpty ? bedConfig.trim() : 'Queen',
      if (amenities.isNotEmpty) 'amenities': jsonEncode(amenities),
    };
    if (photos.isNotEmpty) {
      formMap['photos'] = photos
          .map((p) => MultipartFile.fromBytes(p.bytes, filename: p.fileName))
          .toList();
    }
    final res = await _dio.post('/api/hotel/rooms', data: FormData.fromMap(formMap));
    if (res.data is Map<String, dynamic>) {
      return res.data as Map<String, dynamic>;
    }
    return const {};
  }

  /// PATCH /api/hotel/rooms/{room_id}/status (application/json)
  static Future<void> updateRoomStatus({
    required String roomId,
    required String status,
  }) async {
    await _dio.patch('/api/hotel/rooms/$roomId/status', data: {'status': status});
  }

  /// GET /api/hotel/rooms/{room_number}/active-stay?property_id={property_id}
  static Future<ActiveStaySummary> fetchActiveStay({
    required String roomNumber,
    required String propertyId,
  }) async {
    final res = await _dio.get(
      '/api/hotel/rooms/$roomNumber/active-stay',
      queryParameters: {'property_id': propertyId},
    );
    if (res.data is Map<String, dynamic>) {
      return ActiveStaySummary.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response format from active-stay endpoint');
  }

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}

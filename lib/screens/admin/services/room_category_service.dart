import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../../front_desk/services/hotel_floor_service.dart';
import '../models/room_category_model.dart';
import 'hotel_building_service.dart';

class RoomCategoryService {
  static final Dio _dio = ApiClient().dio;

  /// GET /api/hotel/room-categories?property_id={property_id}[&building_id={building_id}]
  /// Omit `building_id` for property-level categories; pass it for a specific building.
  static Future<List<RoomCategoryItem>> fetchRoomCategories({
    required String propertyId,
    String? buildingId,
  }) async {
    final query = <String, dynamic>{
      'property_id': propertyId.trim(),
      if (buildingId != null && buildingId.trim().isNotEmpty) 'building_id': buildingId.trim(),
    };
    final res = await _dio.get('/api/hotel/room-categories', queryParameters: query);
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map ? (data['categories'] ?? data['items'] ?? data['data']) : null);
    if (list is List) {
      final items = list
          .whereType<Map<String, dynamic>>()
          .map(RoomCategoryItem.fromJson)
          .toList();
      items.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return items;
    }
    return const [];
  }

  /// GET /api/hotel/room-categories/{category_id}
  static Future<RoomCategoryItem> fetchRoomCategoryById(String categoryId) async {
    final res = await _dio.get('/api/hotel/room-categories/$categoryId');
    if (res.data is Map<String, dynamic>) {
      return RoomCategoryItem.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response format from get room category API.');
  }

  /// POST /api/hotel/room-categories (201 Created, multipart/form-data)
  static Future<RoomCategoryItem> createRoomCategory({
    required String tenantId,
    required String propertyId,
    String? buildingId,
    required String name,
    required String basePrice,
    int maxAdults = 2,
    int maxChildren = 1,
    int standardOccupancy = 2,
    String extraBedCharge = '0.00',
    List<String> amenities = const [],
    List<({Uint8List bytes, String fileName})> photos = const [],
  }) async {
    final effectiveTenantId = await HotelFloorService.resolveTenantId(preferredTenantId: tenantId);
    final formMap = <String, dynamic>{
      if (effectiveTenantId.isNotEmpty) 'tenant_id': effectiveTenantId,
      'property_id': propertyId.trim(),
      if (buildingId != null && buildingId.trim().isNotEmpty) 'building_id': buildingId.trim(),
      'name': name.trim(),
      'base_price': basePrice.trim(),
      'max_adults': maxAdults,
      'max_children': maxChildren,
      'standard_occupancy': standardOccupancy,
      'extra_bed_charge': extraBedCharge.trim().isNotEmpty ? extraBedCharge.trim() : '0.00',
      'amenities': jsonEncode(amenities),
    };
    if (photos.isNotEmpty) {
      formMap['photos'] = photos
          .map((p) => MultipartFile.fromBytes(p.bytes, filename: p.fileName))
          .toList();
    }
    final res = await _dio.post('/api/hotel/room-categories', data: FormData.fromMap(formMap));
    if (res.data is Map<String, dynamic>) {
      return RoomCategoryItem.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response format from create room category API.');
  }

  /// PATCH /api/hotel/room-categories/{category_id} (200 OK, multipart/form-data)
  static Future<RoomCategoryItem> updateRoomCategory({
    required String categoryId,
    required String name,
    String? code,
    String? description,
    String? buildingId,
    required String basePrice,
    String? bedConfiguration,
    required int maxOccupancy,
    required int standardOccupancy,
    required String extraBedCharge,
    required List<String> amenities,
    List<({Uint8List bytes, String fileName})> photos = const [],
  }) async {
    final formMap = <String, dynamic>{
      'name': name.trim(),
      if (code != null && code.trim().isNotEmpty) 'code': code.trim(),
      if (description != null) 'description': description.trim(),
      if (buildingId != null && buildingId.trim().isNotEmpty) 'building_id': buildingId.trim(),
      'base_price': basePrice.trim(),
      if (bedConfiguration != null) 'bed_configuration': bedConfiguration.trim(),
      'max_occupancy': maxOccupancy,
      'standard_occupancy': standardOccupancy,
      'extra_bed_charge': extraBedCharge.trim().isNotEmpty ? extraBedCharge.trim() : '0.00',
      'amenities': jsonEncode(amenities),
    };
    if (photos.isNotEmpty) {
      formMap['photos'] = photos
          .map((p) => MultipartFile.fromBytes(p.bytes, filename: p.fileName))
          .toList();
    }
    final res = await _dio.patch(
      '/api/hotel/room-categories/$categoryId',
      data: FormData.fromMap(formMap),
    );
    if (res.data is Map<String, dynamic>) {
      return RoomCategoryItem.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response format from update room category API.');
  }

  /// DELETE /api/hotel/room-categories/{category_id}
  static Future<void> deleteRoomCategory(String categoryId) async {
    await _dio.delete('/api/hotel/room-categories/$categoryId');
  }

  /// GET /api/hotel/amenities?property_id={property_id}&category=Room
  static Future<List<HotelAmenityItem>> fetchAmenities({
    required String propertyId,
    String category = 'Room',
  }) async {
    final res = await _dio.get(
      '/api/hotel/amenities',
      queryParameters: {'property_id': propertyId.trim(), 'category': category},
    );
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map ? (data['amenities'] ?? data['items'] ?? data['data']) : null);
    if (list is List) {
      return list
          .whereType<Map<String, dynamic>>()
          .map(HotelAmenityItem.fromJson)
          .where((a) => a.name.trim().isNotEmpty)
          .toList();
    }
    return const [];
  }

  /// POST /api/hotel/amenities (application/json)
  static Future<HotelAmenityItem> createAmenity({
    required String propertyId,
    required String name,
    String category = 'Room',
    String? icon,
    String? description,
  }) async {
    final res = await _dio.post(
      '/api/hotel/amenities',
      data: {
        'name': name.trim(),
        'category': category,
        'property_id': propertyId.trim(),
        if (icon != null && icon.trim().isNotEmpty) 'icon': icon.trim(),
        if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
        'is_active': true,
      },
    );
    if (res.data is Map<String, dynamic>) {
      return HotelAmenityItem.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response format from create amenity API.');
  }

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}

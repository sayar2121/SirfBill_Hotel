/// Room Inventory Service
library;

import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../models/room_inventory_models.dart';

class FrontDeskRoomInventoryService {
  static final Dio _dio = ApiClient().dio;

  static Future<List<HotelFloorItem>> getFloors(
      {required String buildingId}) async {
    final res = await _dio
        .get('/api/hotel/floors', queryParameters: {'building_id': buildingId});
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(HotelFloorItem.fromJson)
          .toList();
    }
    return [];
  }

  static Future<List<RoomCategoryResponse>> getRoomCategories({
    required String propertyId,
    String? buildingId,
  }) async {
    final params = <String, String>{'property_id': propertyId};
    if (buildingId != null) params['building_id'] = buildingId;
    final res =
        await _dio.get('/api/hotel/room-categories', queryParameters: params);
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(RoomCategoryResponse.fromJson)
          .toList();
    }
    return [];
  }

  static Future<List<RoomResponse>> getRooms({
    required String buildingId,
    String? floorId,
    String? categoryId,
  }) async {
    final params = <String, String>{'building_id': buildingId};
    if (floorId != null) params['floor_id'] = floorId;
    if (categoryId != null) params['category_id'] = categoryId;
    final res = await _dio.get('/api/hotel/rooms', queryParameters: params);
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(RoomResponse.fromJson)
          .toList();
    }
    return [];
  }

  static Future<List<PricingPlanResponse>> getActiveRatePlans(
      {String category = 'ROOM'}) async {
    final res = await _dio
        .get('/api/pricing/plans', queryParameters: {'category': category});
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(PricingPlanResponse.fromJson)
          .toList();
    }
    return [];
  }
}

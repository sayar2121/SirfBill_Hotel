import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/hotel_pricing_models.dart';

class HotelPricingService {
  static final Dio _dio = ApiClient().dio;

  /// GET /api/hotel/pricing-rules
  static Future<List<HotelPricingRule>> fetchPricingRules({
    required String propertyId,
    String? buildingId,
    String? roomCategoryId,
    bool? isActive,
  }) async {
    final res = await _dio.get(
      '/api/hotel/pricing-rules',
      queryParameters: {
        'property_id': propertyId.trim(),
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
        if (roomCategoryId != null && roomCategoryId.isNotEmpty) 'room_category_id': roomCategoryId,
        if (isActive != null) 'is_active': isActive,
      },
    );
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(HotelPricingRule.fromJson)
          .toList();
    }
    return const [];
  }

  /// POST /api/hotel/pricing-rules
  static Future<HotelPricingRule> createPricingRule(Map<String, dynamic> payload) async {
    final res = await _dio.post('/api/hotel/pricing-rules', data: payload);
    if (res.data is Map<String, dynamic>) {
      return HotelPricingRule.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response from create pricing rule endpoint');
  }

  /// PATCH /api/hotel/pricing-rules/{rule_id}
  static Future<HotelPricingRule> updatePricingRule(String ruleId, Map<String, dynamic> payload) async {
    final res = await _dio.patch('/api/hotel/pricing-rules/$ruleId', data: payload);
    if (res.data is Map<String, dynamic>) {
      return HotelPricingRule.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response from update pricing rule endpoint');
  }

  /// PATCH /api/hotel/pricing-rules/{rule_id}/toggle
  static Future<HotelPricingRule> togglePricingRule(String ruleId) async {
    final res = await _dio.patch('/api/hotel/pricing-rules/$ruleId/toggle');
    if (res.data is Map<String, dynamic>) {
      return HotelPricingRule.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response from toggle pricing rule endpoint');
  }

  /// DELETE /api/hotel/pricing-rules/{rule_id}
  static Future<void> deletePricingRule(String ruleId) async {
    await _dio.delete('/api/hotel/pricing-rules/$ruleId');
  }

  /// GET /api/hotel/room-categories?property_id={property_id}
  static Future<List<Map<String, dynamic>>> fetchRoomCategories({
    required String propertyId,
    String? buildingId,
  }) async {
    final res = await _dio.get(
      '/api/hotel/room-categories',
      queryParameters: {
        'property_id': propertyId.trim(),
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      },
    );
    if (res.data is List) {
      return (res.data as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return const [];
  }

  /// PATCH /api/hotel/room-categories/{category_id}/base-price
  static Future<void> updateCategoryBasePrice({
    required String categoryId,
    required String basePrice,
    String? reason,
  }) async {
    await _dio.patch(
      '/api/hotel/room-categories/$categoryId/base-price',
      data: {
        'base_price': basePrice.trim(),
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
  }

  /// GET /api/hotel/pricing-rules/calculate
  static Future<PricingCalculationPreview> calculateEffectiveRate({
    required String propertyId,
    required String categoryId,
    String? checkInDate,
    String? checkOutDate,
    String? buildingId,
  }) async {
    final res = await _dio.get(
      '/api/hotel/pricing-rules/calculate',
      queryParameters: {
        'property_id': propertyId.trim(),
        'category_id': categoryId.trim(),
        if (checkInDate != null && checkInDate.isNotEmpty) 'check_in_date': checkInDate,
        if (checkOutDate != null && checkOutDate.isNotEmpty) 'check_out_date': checkOutDate,
        if (buildingId != null && buildingId.isNotEmpty) 'building_id': buildingId,
      },
    );
    if (res.data is Map<String, dynamic>) {
      return PricingCalculationPreview.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response from pricing calculate endpoint');
  }

  /// GET /api/hotel/pricing-rules/history
  static Future<List<HotelPricingHistoryItem>> fetchPricingHistory({
    required String propertyId,
    String? roomCategoryId,
    int limit = 50,
    int offset = 0,
  }) async {
    final res = await _dio.get(
      '/api/hotel/pricing-rules/history',
      queryParameters: {
        'property_id': propertyId.trim(),
        if (roomCategoryId != null && roomCategoryId.isNotEmpty) 'room_category_id': roomCategoryId,
        'limit': limit,
        'offset': offset,
      },
    );
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map<String, dynamic>>()
          .map(HotelPricingHistoryItem.fromJson)
          .toList();
    }
    return const [];
  }

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}

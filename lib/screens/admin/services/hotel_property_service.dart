import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../models/hotel_property_model.dart';
import 'hotel_building_service.dart';

class HotelPropertyService {
  static final Dio _dio = ApiClient().dio;

  /// GET /api/hotel/properties (200 OK)
  static Future<List<HotelPropertySummary>> fetchProperties() async {
    final res = await _dio.get('/api/hotel/properties');
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map ? (data['properties'] ?? data['items'] ?? data['data']) : null);
    if (list is List) {
      return list
          .whereType<Map<String, dynamic>>()
          .map(HotelPropertySummary.fromJson)
          .where((p) => p.id.isNotEmpty)
          .toList();
    }
    return const [];
  }

  /// GET /api/hotel/properties/{property_id}/full-details (with 404 stale-cache recovery)
  static Future<HotelPropertyDetails?> fetchFullDetails({
    required String propertyId,
    String? adminLoginId,
  }) async {
    final fetched = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(propertyId);
    if (fetched == null) return null;
    return HotelPropertyDetails.fromFullDetailsJson(
      fetched.data,
      adminLoginId: adminLoginId,
    );
  }

  /// PATCH /api/hotel/properties/{property_id} (application/json)
  /// Sends only modified fields. Returns a warning string if the backend endpoint
  /// is not yet implemented (`404` / `405`).
  static Future<String?> updateProperty({
    required String propertyId,
    required Map<String, dynamic> changedFields,
  }) async {
    if (changedFields.isEmpty) return null;
    try {
      await _dio.patch(
        '/api/hotel/properties/$propertyId',
        data: changedFields,
      );
      return null;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 404 || code == 405) {
        return 'Update endpoint (PATCH /api/hotel/properties/{id}) is not yet implemented on the backend.';
      }
      rethrow;
    }
  }

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}

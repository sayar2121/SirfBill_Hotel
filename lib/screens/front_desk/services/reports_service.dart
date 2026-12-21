/// Reports & Analytics Service
library;

import 'package:dio/dio.dart';
import '../../../config/api_client.dart';

class FrontDeskReportsService {
  static final Dio _dio = ApiClient().dio;

  static Future<Map<String, dynamic>> getSourceBreakdown({
    required String propertyId,
    required String startDate,
    required String endDate,
  }) async {
    final res = await _dio.get(
        '/api/hotel/reservations/analytics/source-breakdown',
        queryParameters: {
          'property_id': propertyId,
          'start_date': startDate,
          'end_date': endDate,
        });
    if (res.data is Map<String, dynamic>) {
      return res.data as Map<String, dynamic>;
    }
    return {};
  }

  static Future<Map<String, dynamic>> getHotelSummary(String propertyId) async {
    final res = await _dio.get('/api/hotel/reports/summary',
        queryParameters: {'property_id': propertyId});
    if (res.data is Map<String, dynamic>) {
      return res.data as Map<String, dynamic>;
    }
    return {};
  }
}

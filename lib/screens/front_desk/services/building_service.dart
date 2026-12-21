/// Building & Property Service
library;

import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../models/auth_models.dart';

class FrontDeskBuildingService {
  static final Dio _dio = ApiClient().dio;

  /// Get building details with department logins
  static Future<BuildingDetails?> getBuildingDetails(String buildingId) async {
    try {
      final res = await _dio.get('/api/hotel/buildings/$buildingId');
      if (res.data is Map<String, dynamic>) {
        return BuildingDetails.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  /// Get property full details
  static Future<Map<String, dynamic>?> getPropertyFullDetails(
      String propertyId) async {
    try {
      final res =
          await _dio.get('/api/hotel/properties/$propertyId/full-details');
      if (res.data is Map<String, dynamic>) {
        return res.data as Map<String, dynamic>;
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }
}

import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../models/housekeeping_models.dart';

class HousekeepingService {
  static final Dio _dio = ApiClient().dio;

  static Future<List<T>> _getList<T>(
    String path,
    Map<String, dynamic> query,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    try {
      final res = await _dio.get(path, queryParameters: query);
      final data = res.data;
      final list = data is List ? data : (data is Map ? (data['items'] ?? data['data']) : null);
      if (list is List) {
        return list.whereType<Map>().map((m) => fromJson(Map<String, dynamic>.from(m))).toList();
      }
    } catch (_) {}
    return const [];
  }

  static Future<List<Map<String, dynamic>>> fetchTasks(String propertyId) =>
      _getList('/api/hotel/housekeeping/tasks', {'property_id': propertyId}, (m) => m);

  static Future<void> assignTask(Map<String, dynamic> payload) async {
    try {
      await _dio.post('/api/hotel/housekeeping/tasks', data: payload);
    } catch (_) {}
  }

  static Future<List<HousekeepingLinenItem>> fetchLinen(String propertyId) =>
      _getList('/api/hotel/housekeeping/linen', {'property_id': propertyId}, HousekeepingLinenItem.fromJson);

  static Future<void> saveLinen(Map<String, dynamic> payload) =>
      _dio.post('/api/hotel/housekeeping/linen', data: payload);

  static Future<List<MinibarCheckRecord>> fetchMinibar(String propertyId) =>
      _getList('/api/hotel/housekeeping/minibar', {'property_id': propertyId}, MinibarCheckRecord.fromJson);

  static Future<void> logMinibar(Map<String, dynamic> payload) =>
      _dio.post('/api/hotel/housekeeping/minibar', data: payload);

  static Future<List<LostFoundRecord>> fetchLostFound(String propertyId) =>
      _getList('/api/hotel/housekeeping/lost-found', {'property_id': propertyId}, LostFoundRecord.fromJson);

  static Future<void> createLostFound(Map<String, dynamic> payload) =>
      _dio.post('/api/hotel/housekeeping/lost-found', data: payload);

  static Future<void> updateLostFoundStatus(String id, String status) =>
      _dio.patch('/api/hotel/housekeeping/lost-found/$id', data: {'status': status});

  static Future<List<DamageReportRecord>> fetchDamageReports(String propertyId) =>
      _getList('/api/hotel/housekeeping/damage-reports', {'property_id': propertyId}, DamageReportRecord.fromJson);

  static Future<void> createDamageReport(Map<String, dynamic> payload) =>
      _dio.post('/api/hotel/housekeeping/damage-reports', data: payload);

  static Future<void> updateDamageStatus(String id, String status) =>
      _dio.patch('/api/hotel/housekeeping/damage-reports/$id', data: {'status': status});
}

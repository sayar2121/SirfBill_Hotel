import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/maintenance_models.dart';

class MaintenanceService {
  static final Dio _dio = ApiClient().dio;

  static Future<List<MaintenanceTicket>> fetchTickets(
    String propertyId, {
    String? status,
  }) async {
    try {
      final res = await _dio.get(
        '/api/hotel/maintenance/tickets',
        queryParameters: {
          'property_id': propertyId,
          if (status != null && status.isNotEmpty && status != 'All') 'status': status,
        },
      );
      final data = res.data;
      final list = data is List ? data : (data is Map ? (data['items'] ?? data['tickets'] ?? data['data']) : null);
      if (list is List) {
        return list.whereType<Map>().map((m) => MaintenanceTicket.fromJson(Map<String, dynamic>.from(m))).toList();
      }
    } catch (_) {}
    return const [];
  }

  static Future<MaintenanceTicket> createTicket(Map<String, dynamic> payload) async {
    final res = await _dio.post('/api/hotel/maintenance/tickets', data: payload);
    return MaintenanceTicket.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  static Future<MaintenanceTicket> updateTicket(String id, Map<String, dynamic> payload) async {
    final res = await _dio.patch('/api/hotel/maintenance/tickets/$id', data: payload);
    return MaintenanceTicket.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  static Future<void> deleteTicket(String id) async {
    await _dio.delete('/api/hotel/maintenance/tickets/$id');
  }

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}

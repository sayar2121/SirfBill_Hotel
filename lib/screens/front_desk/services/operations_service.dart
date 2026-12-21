/// Operations Service (Housekeeping, Room Service, Maintenance, Staff)
library;

import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../models/operations_models.dart';

class FrontDeskOperationsService {
  static final Dio _dio = ApiClient().dio;

  // ============================================================
  // HOUSEKEEPING
  // ============================================================

  static Future<HousekeepingTask> createHousekeepingTask(
      HousekeepingTaskCreateRequest request) async {
    final res = await _dio.post('/api/hotel/housekeeping/tasks',
        data: request.toJson());
    if (res.data is Map<String, dynamic>) {
      return HousekeepingTask.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Failed to create housekeeping task');
  }

  static Future<void> updateHousekeepingTaskStatus(
      String taskId, HousekeepingStatusUpdateRequest request) async {
    await _dio.patch('/api/hotel/housekeeping/tasks/$taskId/status',
        data: request.toJson());
  }

  // ============================================================
  // ROOM SERVICE
  // ============================================================

  static Future<RoomServiceOrder> createRoomServiceOrder(
      RoomServiceOrderCreateRequest request) async {
    final res = await _dio.post('/api/hotel/room-service/orders',
        data: request.toJson());
    if (res.data is Map<String, dynamic>) {
      return RoomServiceOrder.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Failed to create room service order');
  }

  static Future<void> updateRoomServiceOrderStatus(
      String orderId, RoomServiceStatusUpdateRequest request) async {
    await _dio.patch('/api/hotel/room-service/orders/$orderId/status',
        data: request.toJson());
  }

  // ============================================================
  // MAINTENANCE
  // ============================================================

  static Future<MaintenanceTicket> createMaintenanceTicket(
      MaintenanceTicketCreateRequest request) async {
    final res = await _dio.post('/api/hotel/maintenance/tickets',
        data: request.toJson());
    if (res.data is Map<String, dynamic>) {
      return MaintenanceTicket.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Failed to create maintenance ticket');
  }

  static Future<void> updateMaintenanceTicketStatus(
      String ticketId, MaintenanceStatusUpdateRequest request) async {
    await _dio.patch('/api/hotel/maintenance/tickets/$ticketId/status',
        data: request.toJson());
  }

  // ============================================================
  // STAFF MANAGEMENT
  // ============================================================

  static Future<List<Map<String, dynamic>>> listBuildingStaff(
      String buildingId) async {
    final res = await _dio.get('/api/hotel/staff/buildings/$buildingId');
    if (res.data is List) {
      return (res.data as List).whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  static Future<void> updateStaff(
      String userId, StaffAssignRequest request) async {
    await _dio.patch('/api/hotel/staff/$userId', data: request.toJson());
  }

  static Future<void> resetStaffPassword(String userId,
      {String? newPassword}) async {
    final params = <String, String>{};
    if (newPassword != null) params['new_password'] = newPassword;
    await _dio.post('/api/hotel/staff/$userId/reset-password',
        queryParameters: params);
  }
}

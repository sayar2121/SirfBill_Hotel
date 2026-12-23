import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../models/staff_hr_models.dart';
import 'hotel_building_service.dart';

class StaffHrService {
  static final Dio _dio = ApiClient().dio;

  static Future<List<T>> _getList<T>(
    String path,
    Map<String, dynamic> query,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    try {
      final res = await _dio.get(path, queryParameters: query);
      final data = res.data;
      final list = data is List ? data : (data is Map ? (data['items'] ?? data['data'] ?? data['staff']) : null);
      if (list is List) {
        return list.whereType<Map>().map((m) => fromJson(Map<String, dynamic>.from(m))).toList();
      }
    } catch (_) {}
    return const [];
  }

  static Future<List<StaffMember>> fetchStaff(
    String propertyId, {
    String? department,
    String? designation,
    String? workStatus,
    String? gender,
    String? q,
  }) =>
      _getList('/api/hotel/staff', {
        'property_id': propertyId,
        if (department != null && department.isNotEmpty && department != 'All') 'department': department,
        if (designation != null && designation.isNotEmpty && designation != 'All') 'designation': designation,
        if (workStatus != null && workStatus.isNotEmpty && workStatus != 'All') 'work_status': workStatus,
        if (gender != null && gender.isNotEmpty && gender != 'All') 'gender': gender,
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      }, StaffMember.fromJson);

  static Future<StaffMember> createStaff(Map<String, dynamic> payload) async {
    final res = await _dio.post('/api/hotel/staff', data: payload);
    return StaffMember.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  static Future<StaffMember> updateStaff(String id, Map<String, dynamic> payload) async {
    final res = await _dio.patch('/api/hotel/staff/$id', data: payload);
    return StaffMember.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  static Future<void> deleteStaff(String id) async {
    await _dio.delete('/api/hotel/staff/$id');
  }

  static Future<StaffMember> uploadPhoto(String staffId, Uint8List bytes, String fileName) async {
    final form = FormData.fromMap({'file': MultipartFile.fromBytes(bytes, filename: fileName)});
    final res = await _dio.post('/api/hotel/staff/$staffId/photo', data: form);
    return StaffMember.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  static Future<List<StaffShift>> fetchShifts(String propertyId) =>
      _getList('/api/hotel/staff/shifts', {'property_id': propertyId}, StaffShift.fromJson);

  static Future<void> createShift(Map<String, dynamic> payload) =>
      _dio.post('/api/hotel/staff/shifts', data: payload);

  static Future<List<StaffAttendance>> fetchAttendance(String propertyId) =>
      _getList('/api/hotel/staff/attendance', {'property_id': propertyId}, StaffAttendance.fromJson);

  static Future<void> markAttendance(Map<String, dynamic> payload) =>
      _dio.post('/api/hotel/staff/attendance', data: payload);

  static Future<List<StaffLeave>> fetchLeaves(String propertyId) =>
      _getList('/api/hotel/staff/leaves', {'property_id': propertyId}, StaffLeave.fromJson);

  static Future<void> applyLeave(Map<String, dynamic> payload) =>
      _dio.post('/api/hotel/staff/leaves', data: payload);

  static Future<void> updateLeaveStatus(String leaveId, String status) =>
      _dio.patch('/api/hotel/staff/leaves/$leaveId', data: {'status': status});

  static Future<List<PayrollRecord>> fetchPayroll(String propertyId) =>
      _getList('/api/hotel/staff/payroll', {'property_id': propertyId}, PayrollRecord.fromJson);

  static Future<void> markPayrollPaid(String payrollId) =>
      _dio.patch('/api/hotel/staff/payroll/$payrollId', data: {'status': 'Paid'});

  static Future<List<SalaryAdvance>> fetchAdvances(String propertyId) =>
      _getList('/api/hotel/staff/advances', {'property_id': propertyId}, SalaryAdvance.fromJson);

  static Future<void> createAdvance(Map<String, dynamic> payload) =>
      _dio.post('/api/hotel/staff/advances', data: payload);

  static Future<void> updateAdvanceStatus(String id, String status) =>
      _dio.patch('/api/hotel/staff/advances/$id', data: {'status': status});

  static Future<List<StaffPerformanceItem>> fetchPerformance(String propertyId) =>
      _getList('/api/hotel/staff/performance', {'property_id': propertyId}, StaffPerformanceItem.fromJson);

  static Future<List<EmployeeActivityLog>> fetchActivityLogs(String propertyId) =>
      _getList('/api/hotel/staff/activity-logs', {'property_id': propertyId}, EmployeeActivityLog.fromJson);

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}

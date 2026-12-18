import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../models/hotel_building_model.dart';
import 'hotel_building_service.dart';

class BuildingDepartmentUsersService {
  static final Dio _dio = ApiClient().dio;

  static const List<String> roles = [
    'building_manager',
    'front_desk',
    'housekeeping',
    'inventory',
    'accounts',
  ];

  /// GET /api/hotel/buildings/{building_id}/department-users
  static Future<List<DepartmentUserItem>> fetchDepartmentUsers(String buildingId) async {
    final res = await _dio.get('/api/hotel/buildings/$buildingId/department-users');
    final data = res.data;
    final cached = await HotelBuildingService.loadCachedBuildingLogins(buildingId);
    final result = <DepartmentUserItem>[];

    if (data is Map<String, dynamic>) {
      final usersMap = data['department_users'];
      if (usersMap is Map<String, dynamic>) {
        for (final role in roles) {
          final raw = usersMap[role];
          if (raw is Map<String, dynamic>) {
            var item = DepartmentUserItem.fromEntry(role, raw);
            if (item.password == null || item.password!.isEmpty) {
              final match = cached.where((c) => c.role == role || c.loginId == item.loginId).firstOrNull;
              if (match?.password != null && match!.password!.isNotEmpty) {
                item = item.copyWith(password: match.password);
              }
            }
            result.add(item);
          } else {
            result.add(DepartmentUserItem(
              role: role,
              userId: '',
              loginId: '',
              name: '',
              isActive: false,
              status: 'not_created',
            ));
          }
        }
      }
    }
    return result;
  }

  /// PATCH /api/hotel/buildings/{building_id}/department-users/{role}
  static Future<DepartmentUserItem> updateDepartmentUser({
    required String buildingId,
    required String role,
    String? name,
    String? password,
    bool? isActive,
  }) async {
    final body = <String, dynamic>{
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      if (password != null && password.trim().isNotEmpty) 'password': password.trim(),
      if (isActive != null) 'is_active': isActive,
    };
    final res = await _dio.patch(
      '/api/hotel/buildings/$buildingId/department-users/$role',
      data: body,
    );
    final data = res.data as Map<String, dynamic>;
    final item = DepartmentUserItem.fromEntry(role, data).copyWith(
      password: password?.trim().isNotEmpty == true ? password!.trim() : null,
      status: (data['is_active'] != false) ? 'active' : 'inactive',
    );
    if (item.password != null && item.password!.isNotEmpty) {
      await _cacheSinglePassword(buildingId, item);
    }
    return item;
  }

  /// POST /api/hotel/buildings/{building_id}/department-users/{role}/reset-password
  static Future<DepartmentUserItem> resetPassword({
    required String buildingId,
    required String role,
  }) async {
    final res = await _dio.post('/api/hotel/buildings/$buildingId/department-users/$role/reset-password');
    final data = res.data as Map<String, dynamic>;
    final item = DepartmentUserItem.fromEntry(role, data).copyWith(status: 'active');
    if (item.password != null && item.password!.isNotEmpty) {
      await _cacheSinglePassword(buildingId, item);
    }
    return item;
  }

  /// DELETE /api/hotel/buildings/{building_id}/department-users/{role}
  static Future<void> deleteDepartmentUser({
    required String buildingId,
    required String role,
  }) async {
    await _dio.delete('/api/hotel/buildings/$buildingId/department-users/$role');
  }

  /// POST /api/hotel/buildings/{building_id}/department-users/recreate
  static Future<List<DepartmentUserItem>> recreateMissing(String buildingId) async {
    final res = await _dio.post('/api/hotel/buildings/$buildingId/department-users/recreate');
    final data = res.data as Map<String, dynamic>;
    final usersMap = data['department_users'] as Map<String, dynamic>? ?? const {};
    final items = <DepartmentUserItem>[];
    for (final role in roles) {
      final raw = usersMap[role];
      if (raw is Map<String, dynamic>) {
        final item = DepartmentUserItem.fromEntry(role, raw);
        items.add(item);
        if (item.password != null && item.password!.isNotEmpty) {
          await _cacheSinglePassword(buildingId, item);
        }
      }
    }
    return items;
  }

  /// POST /api/hotel/buildings/{building_id}/department-users/{role}/recreate
  static Future<DepartmentUserItem> recreateSingle({
    required String buildingId,
    required String role,
  }) async {
    final res = await _dio.post('/api/hotel/buildings/$buildingId/department-users/$role/recreate');
    final data = res.data as Map<String, dynamic>;
    final item = DepartmentUserItem.fromEntry(role, data).copyWith(status: 'active');
    if (item.password != null && item.password!.isNotEmpty) {
      await _cacheSinglePassword(buildingId, item);
    }
    return item;
  }

  static Future<void> _cacheSinglePassword(String buildingId, DepartmentUserItem item) async {
    final existing = await HotelBuildingService.loadCachedBuildingLogins(buildingId);
    final updated = existing.where((e) => e.role != item.role).toList()
      ..add(BuildingRoleLogin(
        keyName: item.role,
        userId: item.userId,
        loginId: item.loginId,
        password: item.password,
        role: item.role,
        name: item.name,
      ));
    await HotelBuildingService.saveBuildingLogins(buildingId, updated);
  }
}

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../config/api_client.dart';
import '../../admin/models/hotel_building_model.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/hotel_floor_model.dart';

class HotelFloorService {
  static final Dio _dio = ApiClient().dio;

  /// Loads property name + all buildings for the selector dropdown.
  static Future<({String propertyId, String propertyName, String tenantId, List<HotelBuilding> buildings})>
      fetchPropertyAndBuildings() async {
    debugPrint('[HotelFloorService] fetchPropertyAndBuildings: resolving default property ID...');
    final initialPropertyId = await HotelBuildingService.resolveDefaultPropertyId();
    debugPrint('[HotelFloorService] initialPropertyId: $initialPropertyId');
    
    final fetched = await HotelBuildingService.fetchPropertyFullDetailsWithFallback(initialPropertyId);
    debugPrint('[HotelFloorService] fetchPropertyFullDetailsWithFallback result: ${fetched != null ? 'success' : 'null'}');
    
    if (fetched == null) {
      debugPrint('[HotelFloorService] fetched is null, returning empty');
      return (propertyId: '', propertyName: '', tenantId: '', buildings: const <HotelBuilding>[]);
    }
    final data = fetched.data;
    final propertyId = fetched.propertyId;
    final propMap = data['property'] is Map ? data['property'] as Map : const {};
    final propertyName = propMap['name']?.toString() ?? '';
    final tenantId = propMap['tenant_id']?.toString() ?? '';
    final rawList = data['buildings'];
    debugPrint('[HotelFloorService] raw buildings list: $rawList');
    final buildings = rawList is List
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map((e) => HotelBuilding.fromJson(e, fallbackPropertyId: propertyId))
            .toList()
        : <HotelBuilding>[];
    debugPrint('[HotelFloorService] parsed buildings count: ${buildings.length}');
    for (final b in buildings) {
      debugPrint('[HotelFloorService] Building: id=${b.id}, name=${b.name}, code=${b.code}, isMain=${b.isMain}');
    }
    return (
      propertyId: propertyId,
      propertyName: propertyName,
      tenantId: tenantId,
      buildings: buildings,
    );
  }

  /// GET /api/hotel/buildings/{building_id}/floors-with-rooms
  static Future<BuildingFloorsResult> fetchFloorsWithRooms({
    required String buildingId,
    String fallbackPropertyId = '',
    String fallbackTenantId = '',
  }) async {
    debugPrint('[HotelFloorService] fetchFloorsWithRooms: buildingId=$buildingId');
    final res = await _dio.get('/api/hotel/buildings/$buildingId/floors-with-rooms');
    debugPrint('[HotelFloorService] Response status: ${res.statusCode}, data: ${res.data}');
    final data = res.data;
    if (data is Map<String, dynamic>) {
      return BuildingFloorsResult.fromJson(
        data,
        fallbackPropertyId: fallbackPropertyId,
        fallbackTenantId: fallbackTenantId,
      );
    }
    throw Exception('Unexpected response format from floors-with-rooms endpoint');
  }

  /// GET /api/hotel/floors?building_id={building_id}
  static Future<List<HotelFloorItem>> fetchFloorsList({
    required String buildingId,
    String fallbackBuildingName = '',
  }) async {
    final res = await _dio.get('/api/hotel/floors', queryParameters: {'building_id': buildingId});
    final data = res.data;
    if (data is List) {
      final list = data
          .whereType<Map<String, dynamic>>()
          .map(
            (e) => HotelFloorItem.fromJson(
              e,
              fallbackBuildingId: buildingId,
              fallbackBuildingName: fallbackBuildingName,
            ),
          )
          .toList();
      list.sort((a, b) => a.floorNumber.compareTo(b.floorNumber));
      return list;
    }
    return const [];
  }

  /// POST /api/hotel/floors (multipart/form-data)
  static Future<HotelFloorItem> createFloor({
    required String tenantId,
    required String propertyId,
    required String buildingId,
    required String buildingName,
    required int floorNumber,
    String? name,
    String? description,
  }) async {
    final effectiveTenantId = await resolveTenantId(
      preferredTenantId: tenantId,
      buildingId: buildingId,
    );
    final formMap = <String, dynamic>{
      if (effectiveTenantId.isNotEmpty) 'tenant_id': effectiveTenantId,
      'property_id': propertyId,
      'building_id': buildingId,
      'floor_number': floorNumber,
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
    };
    final res = await _dio.post('/api/hotel/floors', data: FormData.fromMap(formMap));
    if (res.data is Map<String, dynamic>) {
      return HotelFloorItem.fromJson(
        res.data as Map<String, dynamic>,
        fallbackBuildingId: buildingId,
        fallbackBuildingName: buildingName,
        fallbackPropertyId: propertyId,
        fallbackTenantId: effectiveTenantId,
      );
    }
    throw Exception('Unexpected response format from create floor endpoint');
  }

  /// PATCH /api/hotel/floors/{floor_id} (application/json)
  static Future<HotelFloorItem> updateFloor({
    required String floorId,
    String? name,
    String? description,
    bool? isActive,
  }) async {
    final payload = <String, dynamic>{
      if (name != null) 'name': name.trim(),
      if (description != null) 'description': description.trim(),
      if (isActive != null) 'is_active': isActive,
    };
    final res = await _dio.patch('/api/hotel/floors/$floorId', data: payload);
    if (res.data is Map<String, dynamic>) {
      return HotelFloorItem.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response format from update floor endpoint');
  }

  /// DELETE /api/hotel/floors/{floor_id}
  static Future<void> deleteFloor(String floorId) async {
    await _dio.delete('/api/hotel/floors/$floorId');
  }

  static Future<String> resolveTenantId({
    String preferredTenantId = '',
    String buildingId = '',
  }) async {
    if (preferredTenantId.trim().isNotEmpty) return preferredTenantId.trim();

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('tenant_id') ?? prefs.getString('hotel_tenant_id') ?? '';
    if (saved.trim().isNotEmpty) return saved.trim();

    if (buildingId.isNotEmpty) {
      try {
        final floors = await fetchFloorsList(buildingId: buildingId);
        if (floors.isNotEmpty && floors.first.tenantId.isNotEmpty) {
          return floors.first.tenantId;
        }
      } catch (_) {}
    }

    final token = prefs.getString('access_token') ?? prefs.getString('auth_token') ?? '';
    if (token.split('.').length == 3) {
      try {
        final normalized = base64Url.normalize(token.split('.')[1]);
        final decoded = jsonDecode(utf8.decode(base64Url.decode(normalized)));
        if (decoded is Map) {
          final claim = decoded['tenant_id']?.toString() ?? '';
          if (claim.isNotEmpty) return claim;
        }
      } catch (_) {}
    }

    return '';
  }

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}

import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../config/api_client.dart';
import '../../../config/api_constants.dart';
import '../models/hotel_building_model.dart';

class HotelBuildingService {
  static final Dio _dio = ApiClient().dio;

  static Future<String> _fetchFirstPropertyIdFromApi() async {
    try {
      final res = await _dio.get('/api/hotel/properties');
      final data = res.data;
      String id = '';
      if (data is List && data.isNotEmpty && data.first is Map) {
        id = (data.first as Map)['id']?.toString() ?? '';
      } else if (data is Map) {
        final list = data['properties'] ?? data['items'] ?? data['data'];
        if (list is List && list.isNotEmpty && list.first is Map) {
          id = (list.first as Map)['id']?.toString() ?? '';
        }
      }
      if (id.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('property_id', id);
      }
      return id;
    } catch (_) {
      return '';
    }
  }

  static Future<String> resolveDefaultPropertyId() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPropId = prefs.getString('property_id')?.trim() ?? '';
    if (savedPropId.isNotEmpty) return savedPropId;

    final fetched = await _fetchFirstPropertyIdFromApi();
    if (fetched.isNotEmpty) return fetched;

    final outletId = prefs.getString('assigned_outlet_id')?.trim() ?? '';
    return outletId;
  }

  /// Fetches `/api/hotel/properties/{propertyId}/full-details`.
  /// On 404 (stale/invalid cached ID), clears cached `property_id`, fetches
  /// `/api/hotel/properties`, and retries with the first valid property ID.
  static Future<({String propertyId, Map<String, dynamic> data})?> fetchPropertyFullDetailsWithFallback(
    String propertyId,
  ) async {
    final initialId = propertyId.trim();
    if (initialId.isEmpty) {
      final fallbackId = await _fetchFirstPropertyIdFromApi();
      if (fallbackId.isEmpty) return null;
      final res = await _dio.get('/api/hotel/properties/$fallbackId/full-details');
      if (res.data is Map<String, dynamic>) {
        return (propertyId: fallbackId, data: res.data as Map<String, dynamic>);
      }
      return null;
    }

    try {
      final res = await _dio.get('/api/hotel/properties/$initialId/full-details');
      if (res.data is Map<String, dynamic>) {
        return (propertyId: initialId, data: res.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode != 404) rethrow;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('property_id');
      final nextId = await _fetchFirstPropertyIdFromApi();
      if (nextId.isEmpty || nextId == initialId) return null;
      final retryRes = await _dio.get('/api/hotel/properties/$nextId/full-details');
      if (retryRes.data is Map<String, dynamic>) {
        return (propertyId: nextId, data: retryRes.data as Map<String, dynamic>);
      }
      return null;
    }
  }

  /// GET /api/hotel/properties/{property_id}/full-details
  static Future<({String propertyId, String propertyName, List<HotelBuilding> buildings})> fetchBuildingsWithProperty({
    required String propertyId,
  }) async {
    final fetched = await fetchPropertyFullDetailsWithFallback(propertyId);
    if (fetched == null) {
      return (propertyId: '', propertyName: '', buildings: const <HotelBuilding>[]);
    }
    final data = fetched.data;
    final resolvedId = fetched.propertyId;
    final propMap = data['property'];
    final propName = propMap is Map ? (propMap['name']?.toString() ?? '') : '';
    final rawList = data['buildings'];
    if (rawList is List) {
      final buildings = rawList
          .whereType<Map<String, dynamic>>()
          .map((e) => HotelBuilding.fromJson(e, fallbackPropertyId: resolvedId))
          .toList();
      final merged = await Future.wait(buildings.map(_mergeCachedLogins));
      return (propertyId: resolvedId, propertyName: propName, buildings: merged);
    }
    return (propertyId: resolvedId, propertyName: propName, buildings: const <HotelBuilding>[]);
  }

  /// GET /api/hotel/properties/{property_id}/full-details
  static Future<HotelBuilding> fetchBuildingById(String buildingId) async {
    final res = await ApiClient().dio.get('/api/hotel/buildings/$buildingId');
    final data = res.data;
    if (data is Map<String, dynamic>) {
      final inner = data['building'] is Map<String, dynamic> ? data['building'] as Map<String, dynamic> : data;
      return HotelBuilding.fromJson(inner);
    }
    throw Exception('Invalid building response');
  }

  static Future<List<HotelBuilding>> fetchBuildings({required String propertyId}) async {
    final result = await fetchBuildingsWithProperty(propertyId: propertyId);
    return result.buildings;
  }

  static Future<void> saveBuildingLogins(
    String buildingId,
    List<BuildingRoleLogin> logins,
  ) async {
    if (buildingId.isEmpty || logins.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(logins.map((l) => l.toJson()).toList());
    await prefs.setString('building_logins_$buildingId', encoded);
  }

  static Future<List<BuildingRoleLogin>> loadCachedBuildingLogins(String buildingId) async {
    if (buildingId.isEmpty) return const [];
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('building_logins_$buildingId');
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map((m) => BuildingRoleLogin.fromEntry(m['key_name']?.toString() ?? m['role']?.toString() ?? '', m))
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  static Future<HotelBuilding> _mergeCachedLogins(HotelBuilding b) async {
    final cached = await loadCachedBuildingLogins(b.id);
    if (cached.isEmpty) return b;
    if (b.logins.isEmpty) {
      return HotelBuilding(
        id: b.id,
        propertyId: b.propertyId,
        tenantId: b.tenantId,
        name: b.name,
        code: b.code,
        tradeLicenceNo: b.tradeLicenceNo,
        gstNo: b.gstNo,
        fireLicenceNo: b.fireLicenceNo,
        description: b.description,
        totalFloors: b.totalFloors,
        address: b.address,
        amenities: b.amenities,
        hasElevator: b.hasElevator,
        hasParking: b.hasParking,
        isActive: b.isActive,
        isMain: b.isMain,
        gstCertificateFile: b.gstCertificateFile,
        fireLicenceFile: b.fireLicenceFile,
        tradeLicenceFile: b.tradeLicenceFile,
        profileImageUrl: b.profileImageUrl,
        photos: b.photos,
        createdAt: b.createdAt,
        logins: cached,
      );
    }

    final merged = b.logins.map((login) {
      if (login.password != null && login.password!.isNotEmpty) return login;
      final match = cached.where((c) => c.loginId == login.loginId || c.role == login.role).firstOrNull;
      if (match?.password == null || match!.password!.isEmpty) return login;
      return BuildingRoleLogin(
        keyName: login.keyName,
        userId: login.userId,
        loginId: login.loginId,
        password: match.password,
        role: login.role,
        name: login.name,
      );
    }).toList();

    return HotelBuilding(
      id: b.id,
      propertyId: b.propertyId,
      tenantId: b.tenantId,
      name: b.name,
      code: b.code,
      tradeLicenceNo: b.tradeLicenceNo,
      gstNo: b.gstNo,
      fireLicenceNo: b.fireLicenceNo,
      description: b.description,
      totalFloors: b.totalFloors,
      address: b.address,
      amenities: b.amenities,
      hasElevator: b.hasElevator,
      hasParking: b.hasParking,
      isActive: b.isActive,
      isMain: b.isMain,
      gstCertificateFile: b.gstCertificateFile,
      fireLicenceFile: b.fireLicenceFile,
      tradeLicenceFile: b.tradeLicenceFile,
      profileImageUrl: b.profileImageUrl,
      photos: b.photos,
      createdAt: b.createdAt,
      logins: merged,
    );
  }

  /// POST /api/hotel/buildings (201 Created)
  static Future<CreateBuildingResult> createBuilding(
    Map<String, dynamic> payload, {
    Uint8List? profileImageBytes,
    String? profileImageFileName,
    List<({Uint8List bytes, String fileName})> photoFiles = const [],
  }) async {
    final formMap = <String, dynamic>{};
    payload.forEach((k, v) {
      if (v == null) return;
      if (k == 'amenities' && v is List) {
        formMap[k] = jsonEncode(v);
      } else {
        formMap[k] = v;
      }
    });
    if (profileImageBytes != null && profileImageFileName != null) {
      formMap['profile_image'] = MultipartFile.fromBytes(profileImageBytes, filename: profileImageFileName);
    }
    if (photoFiles.isNotEmpty) {
      formMap['photos'] = photoFiles
          .map((p) => MultipartFile.fromBytes(p.bytes, filename: p.fileName))
          .toList();
    }
    final res = await _dio.post(
      '/api/hotel/buildings',
      data: FormData.fromMap(formMap),
    );
    final data = res.data;
    if (data is Map<String, dynamic>) {
      final result = CreateBuildingResult.fromJson(data);
      await saveBuildingLogins(result.building.id, result.logins);
      return result;
    }
    throw const FormatException('Unexpected response format from create building API.');
  }

  /// PATCH /api/hotel/buildings/{building_id} (200 OK, multipart/form-data)
  static Future<HotelBuilding> updateBuildingPatch({
    required String buildingId,
    required String name,
    String? code,
    required int totalFloors,
    String? address,
    String? description,
    required List<String> amenities,
    required bool hasElevator,
    required bool hasParking,
    required bool isActive,
    required bool isMain,
    String? tradeLicenceNo,
    String? gstNo,
    String? fireLicenceNo,
    Uint8List? tradeLicenceBytes,
    String? tradeLicenceFileName,
    Uint8List? gstCertificateBytes,
    String? gstCertificateFileName,
    Uint8List? fireLicenceBytes,
    String? fireLicenceFileName,
    Uint8List? profileImageBytes,
    String? profileImageFileName,
    List<({Uint8List bytes, String fileName})> photoFiles = const [],
  }) async {
    final formMap = <String, dynamic>{
      'name': name.trim(),
      if (code != null && code.trim().isNotEmpty) 'code': code.trim(),
      'total_floors': totalFloors,
      if (address != null) 'address': address.trim(),
      if (description != null) 'description': description.trim(),
      'amenities': jsonEncode(amenities),
      'has_elevator': hasElevator,
      'has_parking': hasParking,
      'is_active': isActive,
      'is_main': isMain,
      if (tradeLicenceNo != null) 'trade_licence_no': tradeLicenceNo.trim(),
      if (gstNo != null) 'gst_no': gstNo.trim(),
      if (fireLicenceNo != null) 'fire_licence_no': fireLicenceNo.trim(),
    };

    if (tradeLicenceBytes != null && tradeLicenceFileName != null) {
      formMap['trade_licence'] = MultipartFile.fromBytes(tradeLicenceBytes, filename: tradeLicenceFileName);
    }
    if (gstCertificateBytes != null && gstCertificateFileName != null) {
      formMap['gst_certificate'] = MultipartFile.fromBytes(gstCertificateBytes, filename: gstCertificateFileName);
    }
    if (fireLicenceBytes != null && fireLicenceFileName != null) {
      formMap['fire_licence'] = MultipartFile.fromBytes(fireLicenceBytes, filename: fireLicenceFileName);
    }
    if (profileImageBytes != null && profileImageFileName != null) {
      formMap['profile_image'] = MultipartFile.fromBytes(profileImageBytes, filename: profileImageFileName);
    }
    if (photoFiles.isNotEmpty) {
      formMap['photos'] = photoFiles
          .map((p) => MultipartFile.fromBytes(p.bytes, filename: p.fileName))
          .toList();
    }

    final res = await _dio.patch(
      '/api/hotel/buildings/$buildingId',
      data: FormData.fromMap(formMap),
    );
    if (res.data is Map<String, dynamic>) {
      final updated = HotelBuilding.fromJson(res.data as Map<String, dynamic>);
      return _mergeCachedLogins(updated);
    }
    throw const FormatException('Unexpected response format from update building API.');
  }

  /// POST /api/hotel/buildings/{building_id}/licenses (201 Created, multipart/form-data)
  static Future<Map<String, dynamic>> uploadBuildingLicenses({
    required String buildingId,
    Uint8List? tradeLicenceBytes,
    String? tradeLicenceFileName,
    Uint8List? gstCertificateBytes,
    String? gstCertificateFileName,
    Uint8List? fireLicenceBytes,
    String? fireLicenceFileName,
    String? tradeLicenceNo,
    String? gstNo,
    String? fireLicenceNo,
  }) async {
    final formMap = <String, dynamic>{};

    if (tradeLicenceNo != null && tradeLicenceNo.trim().isNotEmpty) {
      formMap['trade_licence_no'] = tradeLicenceNo.trim();
    }
    if (gstNo != null && gstNo.trim().isNotEmpty) {
      formMap['gst_no'] = gstNo.trim();
    }
    if (fireLicenceNo != null && fireLicenceNo.trim().isNotEmpty) {
      formMap['fire_licence_no'] = fireLicenceNo.trim();
    }

    if (tradeLicenceBytes != null && tradeLicenceFileName != null) {
      formMap['trade_licence'] = MultipartFile.fromBytes(
        tradeLicenceBytes,
        filename: tradeLicenceFileName,
      );
    }
    if (gstCertificateBytes != null && gstCertificateFileName != null) {
      formMap['gst_certificate'] = MultipartFile.fromBytes(
        gstCertificateBytes,
        filename: gstCertificateFileName,
      );
    }
    if (fireLicenceBytes != null && fireLicenceFileName != null) {
      formMap['fire_licence'] = MultipartFile.fromBytes(
        fireLicenceBytes,
        filename: fireLicenceFileName,
      );
    }

    final formData = FormData.fromMap(formMap);
    final res = await _dio.post(
      '/api/hotel/buildings/$buildingId/licenses',
      data: formData,
    );
    if (res.data is Map<String, dynamic>) {
      return res.data as Map<String, dynamic>;
    }
    return const {};
  }

  /// DELETE /api/hotel/buildings/{building_id} (204 No Content)
  static Future<void> deleteBuilding(String buildingId) async {
    await _dio.delete('/api/hotel/buildings/$buildingId');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('building_logins_$buildingId');
  }

  static String extractErrorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final detail = data['detail'];
        if (detail is String && detail.isNotEmpty) return detail;
        if (detail is List && detail.isNotEmpty) {
          final first = detail.first;
          if (first is Map && first['msg'] != null) {
            final loc = first['loc'] is List ? (first['loc'] as List).join('.') : '';
            return loc.isNotEmpty ? '$loc: ${first['msg']}' : first['msg'].toString();
          }
        }
        if (data['message'] != null) return data['message'].toString();
      }
      if (error.type == DioExceptionType.connectionError) {
        return 'Cannot reach backend server (${ApiConstants.baseUrl}). '
            'Verify the server is running, reachable on your network, and returning CORS headers (not a 500 error).';
      }
      return error.message ?? 'Network error while communicating with server.';
    }
    return error.toString();
  }
}

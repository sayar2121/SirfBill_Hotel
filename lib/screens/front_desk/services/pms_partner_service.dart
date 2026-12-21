import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../../admin/services/hotel_building_service.dart';
import '../models/pms_reservation_models.dart';

class PmsPartnerService {
  static final Dio _dio = ApiClient().dio;

  // --- Guests ---
  static Future<List<PmsGuestOption>> fetchGuests({
    required String propertyId,
    String? search,
  }) async {
    final res = await _dio.get(
      '/api/hotel/guests',
      queryParameters: {
        'property_id': propertyId,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map ? (data['guests'] ?? data['items'] ?? data['data']) : null);
    if (list is List) {
      return list
          .whereType<Map<String, dynamic>>()
          .map(PmsGuestOption.fromJson)
          .where((g) => g.id.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static Future<PmsGuestOption> createGuest({
    required String propertyId,
    required String fullName,
    required String phone,
    String? email,
  }) async {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    final firstName = parts.isNotEmpty ? parts.first : fullName.trim();
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    final res = await _dio.post(
      '/api/hotel/guests',
      data: {
        'property_id': propertyId,
        'full_name': fullName.trim(),
        'first_name': firstName,
        if (lastName.isNotEmpty) 'last_name': lastName,
        'phone': phone.trim(),
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
      },
    );
    if (res.data is Map<String, dynamic>) {
      return PmsGuestOption.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response format from create guest API');
  }

  // --- Generic Partner CRUD Helper ---
  static Future<List<PmsPartnerOption>> _listPartners(String segment, String propertyId) async {
    final res = await _dio.get(
      '/api/hotel/reservations/$segment',
      queryParameters: {'property_id': propertyId},
    );
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map ? (data['items'] ?? data['data'] ?? data[segment.replaceAll('-', '_')]) : null);
    if (list is List) {
      return list
          .whereType<Map<String, dynamic>>()
          .map(PmsPartnerOption.fromJson)
          .where((p) => p.id.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static Future<PmsPartnerOption> _createPartner(String segment, Map<String, dynamic> body) async {
    final res = await _dio.post('/api/hotel/reservations/$segment', data: body);
    if (res.data is Map<String, dynamic>) {
      return PmsPartnerOption.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response creating $segment');
  }

  static Future<PmsPartnerOption> _updatePartner(String segment, String id, Map<String, dynamic> body) async {
    final res = await _dio.patch('/api/hotel/reservations/$segment/$id', data: body);
    if (res.data is Map<String, dynamic>) {
      return PmsPartnerOption.fromJson(res.data as Map<String, dynamic>);
    }
    throw Exception('Unexpected response updating $segment');
  }

  // Corporates
  static Future<List<PmsPartnerOption>> fetchCorporates(String propertyId) =>
      _listPartners('corporates', propertyId);
  static Future<PmsPartnerOption> createCorporate(Map<String, dynamic> body) =>
      _createPartner('corporates', body);
  static Future<PmsPartnerOption> updateCorporate(String id, Map<String, dynamic> body) =>
      _updatePartner('corporates', id, body);

  // Travel Agents
  static Future<List<PmsPartnerOption>> fetchTravelAgents(String propertyId) =>
      _listPartners('travel-agents', propertyId);
  static Future<PmsPartnerOption> createTravelAgent(Map<String, dynamic> body) =>
      _createPartner('travel-agents', body);
  static Future<PmsPartnerOption> updateTravelAgent(String id, Map<String, dynamic> body) =>
      _updatePartner('travel-agents', id, body);

  // OTAs
  static Future<List<PmsPartnerOption>> fetchOtas(String propertyId) =>
      _listPartners('otas', propertyId);
  static Future<PmsPartnerOption> createOta(Map<String, dynamic> body) =>
      _createPartner('otas', body);
  static Future<PmsPartnerOption> updateOta(String id, Map<String, dynamic> body) =>
      _updatePartner('otas', id, body);

  // Group Bookings
  static Future<List<PmsPartnerOption>> fetchGroupBookings(String propertyId) =>
      _listPartners('group-bookings', propertyId);
  static Future<PmsPartnerOption> createGroupBooking(Map<String, dynamic> body) =>
      _createPartner('group-bookings', body);
  static Future<PmsPartnerOption> updateGroupBooking(String id, Map<String, dynamic> body) =>
      _updatePartner('group-bookings', id, body);

  static String extractErrorMessage(Object e) => HotelBuildingService.extractErrorMessage(e);
}
